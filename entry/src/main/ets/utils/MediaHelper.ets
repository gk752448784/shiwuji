import { common } from '@kit.AbilityKit';
import { camera, cameraPicker } from '@kit.CameraKit';
import { photoAccessHelper } from '@kit.MediaLibraryKit';
import { image } from '@kit.ImageKit';
import { fileIo as fs, fileUri } from '@kit.CoreFileKit';
import { subjectSegmentation } from '@kit.CoreVisionKit';
import { isCutoutPhotoPath } from '../storage/BackupValidator';

function getPhotosDir(context: common.Context): string {
  const dir = `${context.filesDir}/photos`;
  try {
    if (!fs.accessSync(dir)) {
      fs.mkdirSync(dir);
    }
  } catch (_e) {}
  return dir;
}

export function isCutoutPhoto(path: string): boolean {
  return isCutoutPhotoPath(path);
}

export function discardGeneratedPhoto(context: common.Context, uri: string): void {
  if (uri.length === 0) {
    return;
  }
  try {
    const name = new fileUri.FileUri(uri).name;
    const path = `${context.filesDir}/photos/${name}`;
    if (/^(img|cut)_[0-9]+_[a-z0-9]+\.(jpg|png)$/.test(name) && fileUri.getUriFromPath(path) === uri) {
      fs.unlinkSync(path);
    }
  } catch (_e) {}
}

function writeSandboxPhoto(path: string, bytes: ArrayBuffer): string {
  const file = fs.openSync(path, fs.OpenMode.CREATE | fs.OpenMode.READ_WRITE | fs.OpenMode.TRUNC);
  let saved = false;
  try {
    if (bytes.byteLength === 0 || fs.writeSync(file.fd, bytes) !== bytes.byteLength) {
      throw new Error('照片文件写入不完整');
    }
    const uri = fileUri.getUriFromPath(path);
    fs.closeSync(file);
    saved = true;
    return uri;
  } finally {
    if (!saved) {
      try {
        fs.closeSync(file);
      } catch (_e) {}
      try {
        fs.unlinkSync(path);
      } catch (_e) {}
    }
  }
}

async function compressUriToSandbox(context: common.Context, srcUri: string): Promise<string> {
  let srcFile: fs.File | null = null;
  let imgSource: image.ImageSource | null = null;
  let pixelMap: image.PixelMap | null = null;
  let packer: image.ImagePacker | null = null;
  try {
    const keepPng = srcUri.toLowerCase().endsWith('.png');
    srcFile = fs.openSync(srcUri, fs.OpenMode.READ_ONLY);
    imgSource = image.createImageSource(srcFile.fd);
    // Decode first so system applies EXIF orientation accurately before scaling
    pixelMap = await imgSource.createPixelMap({ editable: true });
    const pmInfo = await pixelMap.getImageInfo();
    const maxEdge = 1080;
    const w = pmInfo.size.width;
    const h = pmInfo.size.height;
    if (w > maxEdge || h > maxEdge) {
      const ratio = maxEdge / Math.max(w, h);
      await pixelMap.scale(ratio, ratio);
    }
    packer = image.createImagePacker();
    const packedBuf = await packer.packToData(pixelMap, {
      format: keepPng ? 'image/png' : 'image/jpeg',
      quality: keepPng ? 92 : 82
    });
    const ext = keepPng ? 'png' : 'jpg';
    const outPath = `${getPhotosDir(context)}/img_${Date.now()}_${Math.random().toString(36).slice(2)}.${ext}`;
    return writeSandboxPhoto(outPath, packedBuf);
  } finally {
    if (packer) {
      try {
        packer.release();
      } catch (_e) {}
    }
    if (pixelMap) {
      try {
        pixelMap.release();
      } catch (_e) {}
    }
    if (imgSource) {
      try {
        imgSource.release();
      } catch (_e) {}
    }
    if (srcFile) {
      try {
        fs.closeSync(srcFile);
      } catch (_e) {}
    }
  }
}

export async function cutoutPhotoToSandbox(context: common.Context, srcUri: string): Promise<string> {
  if (!canIUse('SystemCapability.AI.Vision.SubjectSegmentation')) {
    return '';
  }
  let srcFile: fs.File | null = null;
  let imgSource: image.ImageSource | null = null;
  let pixelMap: image.PixelMap | null = null;
  let fgPixelMap: image.PixelMap | null = null;
  let packer: image.ImagePacker | null = null;
  let segInited = false;
  let savingResult = false;
  try {
    srcFile = fs.openSync(srcUri, fs.OpenMode.READ_ONLY);
    imgSource = image.createImageSource(srcFile.fd);
    pixelMap = await imgSource.createPixelMap({
      editable: true,
      desiredPixelFormat: image.PixelMapFormat.RGBA_8888
    });
    const pmInfo = await pixelMap.getImageInfo();
    const maxEdge = 1080;
    if (pmInfo.size.width > maxEdge || pmInfo.size.height > maxEdge) {
      const ratio = maxEdge / Math.max(pmInfo.size.width, pmInfo.size.height);
      await pixelMap.scale(ratio, ratio);
    }

    segInited = await subjectSegmentation.init();
    if (!segInited) {
      return '';
    }
    const segRes = await subjectSegmentation.doSegmentation(
      { pixelMap },
      { maxCount: 1, enableSubjectForegroundImage: true }
    );
    if (!segRes || segRes.subjectCount <= 0 || !segRes.fullSubject || !segRes.fullSubject.foregroundImage) {
      return '';
    }
    fgPixelMap = segRes.fullSubject.foregroundImage;
    const fgInfo = await fgPixelMap.getImageInfo();
    const rect = segRes.fullSubject.subjectRectangle;
    if (rect && rect.width > 16 && rect.height > 16) {
      const pad = Math.round(Math.max(rect.width, rect.height) * 0.04);
      const cropX = Math.max(0, Math.floor(rect.left) - pad);
      const cropY = Math.max(0, Math.floor(rect.top) - pad);
      const cropW = Math.min(fgInfo.size.width - cropX, Math.ceil(rect.width) + pad * 2);
      const cropH = Math.min(fgInfo.size.height - cropY, Math.ceil(rect.height) + pad * 2);
      if (cropW > 16 && cropH > 16) {
        await fgPixelMap.crop({
          x: cropX,
          y: cropY,
          size: { width: cropW, height: cropH }
        });
      }
    }

    savingResult = true;
    packer = image.createImagePacker();
    const packedBuf = await packer.packToData(fgPixelMap, {
      format: 'image/png',
      quality: 92
    });
    const outPath = `${getPhotosDir(context)}/cut_${Date.now()}_${Math.random().toString(36).slice(2)}.png`;
    return writeSandboxPhoto(outPath, packedBuf);
  } catch (_e) {
    if (savingResult) {
      throw new Error('无法保存抠图结果');
    }
    return '';
  } finally {
    if (segInited) {
      try {
        await subjectSegmentation.release();
      } catch (_e) {}
    }
    if (packer) {
      try {
        packer.release();
      } catch (_e) {}
    }
    if (fgPixelMap) {
      try {
        fgPixelMap.release();
      } catch (_e) {}
    }
    if (pixelMap) {
      try {
        pixelMap.release();
      } catch (_e) {}
    }
    if (imgSource) {
      try {
        imgSource.release();
      } catch (_e) {}
    }
    if (srcFile) {
      try {
        fs.closeSync(srcFile);
      } catch (_e) {}
    }
  }
}

export async function takePhotoToSandbox(context: common.UIAbilityContext): Promise<string> {
  let sourceUri = '';
  try {
    const profile: cameraPicker.PickerProfile = {
      cameraPosition: camera.CameraPosition.CAMERA_POSITION_BACK
    };
    const result = await cameraPicker.pick(context, [cameraPicker.PickerMediaType.PHOTO], profile);
    if (result && result.resultCode === 0 && result.resultUri) {
      sourceUri = result.resultUri;
    }
  } catch (_e) {}
  return sourceUri ? compressUriToSandbox(context, sourceUri) : '';
}

export async function pickPhotoToSandbox(context: common.UIAbilityContext): Promise<string> {
  let sourceUri = '';
  try {
    const options = new photoAccessHelper.PhotoSelectOptions();
    options.MIMEType = photoAccessHelper.PhotoViewMIMETypes.IMAGE_TYPE;
    options.maxSelectNumber = 1;
    const picker = new photoAccessHelper.PhotoViewPicker();
    const res = await picker.select(options);
    if (res && res.photoUris && res.photoUris.length > 0) {
      sourceUri = res.photoUris[0];
    }
  } catch (_e) {}
  return sourceUri ? compressUriToSandbox(context, sourceUri) : '';
}

export function clearAllSandboxPhotos(context: common.Context): boolean {
  let cleared = true;
  try {
    const dir = `${context.filesDir}/photos`;
    if (fs.accessSync(dir)) {
      const files = fs.listFileSync(dir);
      for (let i = 0; i < files.length; i++) {
        try {
          fs.unlinkSync(`${dir}/${files[i]}`);
        } catch (_e) {
          cleared = false;
        }
      }
    }
  } catch (_e) {
    cleared = false;
  }
  return cleared;
}

export async function savePixelMapToGallery(
  context: common.UIAbilityContext,
  pixelMap: image.PixelMap
): Promise<boolean> {
  let packer: image.ImagePacker | null = null;
  let dstFile: fs.File | null = null;
  try {
    packer = image.createImagePacker();
    const buf = await packer.packToData(pixelMap, {
      format: 'image/png',
      quality: 96
    });
    const helper = photoAccessHelper.getPhotoAccessHelper(context);
    const assetUri = await helper.createAsset(photoAccessHelper.PhotoType.IMAGE, 'png');
    dstFile = await fs.open(assetUri, fs.OpenMode.READ_WRITE | fs.OpenMode.CREATE);
    await fs.write(dstFile.fd, buf);
    return true;
  } catch (_e) {
    return false;
  } finally {
    if (packer) {
      try {
        packer.release();
      } catch (_e) {}
    }
    if (dstFile) {
      try {
        fs.closeSync(dstFile);
      } catch (_e) {}
    }
  }
}
