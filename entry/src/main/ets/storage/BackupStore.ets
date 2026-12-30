import { common } from '@kit.AbilityKit';
import { fileIo as fs, fileUri, picker } from '@kit.CoreFileKit';
import { AppData, formatDate, pad2 } from '../model/Models';
import { checkPhotoBytes, validateBackupData } from './BackupValidator';
import { BackupZip, decodeBackupText, encodeBackupText, readBackupPhoto, writeBackupBytes } from './BackupZip';
import { DataStore } from './DataStore';
import { isCutoutPhoto } from '../utils/MediaHelper';

const MANIFEST_NAME = 'backup.json';
const BACKUP_FORMAT = 'com.cloud.shiwuji.backup';

interface BackupManifest {
  format: string;
  version: number;
  createdAt: number;
  data: AppData;
}

export interface PreparedBackup {
  stagingDir: string;
  manifest: BackupManifest;
  recordCount: number;
  photoCount: number;
  dateLabel: string;
}

function validateData(data: AppData): void {
  validateBackupData(data);
}

function checkPhoto(bytes: Uint8Array, name: string): void {
  checkPhotoBytes(bytes, name);
}

function removePhoto(path: string): void {
  try {
    fs.unlinkSync(path);
  } catch (_e) {}
}

export class BackupStore {
  private static activeStages = new Set<string>();

  static clearAbandonedStages(context: common.Context): void {
    try {
      const names = fs.listFileSync(context.filesDir);
      names.forEach((name: string) => {
        const dir = `${context.filesDir}/${name}`;
        if (/^backup_[0-9]+_[a-z0-9]*$/.test(name) && !BackupStore.activeStages.has(dir)) {
          BackupStore.removeStage(dir);
        }
      });
    } catch (_e) {}
  }

  private static createStage(context: common.Context): string {
    const dir = `${context.filesDir}/backup_${Date.now()}_${Math.random().toString(36).slice(2)}`;
    fs.mkdirSync(dir);
    BackupStore.activeStages.add(dir);
    return dir;
  }

  private static removeStage(dir: string): void {
    BackupStore.activeStages.delete(dir);
    try {
      fs.rmdirSync(dir);
    } catch (_e) {}
  }

  static discard(backup: PreparedBackup | null): void {
    if (backup) {
      BackupStore.removeStage(backup.stagingDir);
    }
  }

  static async exportFile(context: common.UIAbilityContext, current: AppData): Promise<string> {
    const data = JSON.parse(JSON.stringify(current)) as AppData;
    validateData(data);
    const photoDir = `${context.filesDir}/photos`;
    const sources: string[] = [];
    let skippedPhotos = 0;
    for (let i = 0; i < data.items.length; i++) {
      const item = data.items[i];
      if (!item.photoPath) {
        continue;
      }
      try {
        const source = new fileUri.FileUri(item.photoPath).name;
        if (!/^[a-zA-Z0-9_-]+\.(jpg|png)$/.test(source) ||
          item.photoPath !== fileUri.getUriFromPath(`${photoDir}/${source}`)) {
          throw new Error('照片路径无法定位');
        }
        const name = isCutoutPhoto(source) ? `cut_${i}.png` :
          `photo_${i}.${source.endsWith('.png') ? 'png' : 'jpg'}`;
        checkPhoto(await readBackupPhoto(item.photoPath), name);
        sources[i] = item.photoPath;
        item.photoPath = name;
      } catch (_e) {
        item.photoPath = '';
        skippedPhotos++;
      }
    }

    const stage = BackupStore.createStage(context);
    const archive = `${stage}/backup.zip`;
    const manifest: BackupManifest = { format: BACKUP_FORMAT, version: 1, createdAt: Date.now(), data };
    try {
      const file = await fs.open(archive, fs.OpenMode.CREATE | fs.OpenMode.WRITE_ONLY | fs.OpenMode.TRUNC);
      try {
        const zip = new BackupZip(file.fd);
        await zip.writeEntry(MANIFEST_NAME, encodeBackupText(JSON.stringify(manifest)));
        for (let i = 0; i < data.items.length; i++) {
          const name = data.items[i].photoPath;
          if (!name) {
            continue;
          }
          let bytes: Uint8Array;
          try {
            bytes = await readBackupPhoto(sources[i]);
            checkPhoto(bytes, name);
          } catch (_e) {
            throw new Error(`「${data.items[i].name}」的照片缺失或损坏，备份未导出`);
          }
          await zip.writeEntry(name, bytes);
        }
        await zip.finish(false);
      } finally {
        await fs.close(file.fd);
      }

      const created = new Date(manifest.createdAt);
      const day = formatDate(created).replace(/-/g, '');
      const time = pad2(created.getHours()) + pad2(created.getMinutes()) + pad2(created.getSeconds());
      const options = new picker.DocumentSaveOptions();
      options.newFileNames = [`拾物记备份-${day}-${time}.zip`];
      const uris = await new picker.DocumentViewPicker(context).save(options);
      if (uris.length === 0) {
        return '';
      }
      const dest = await fs.open(uris[0], fs.OpenMode.WRITE_ONLY);
      try {
        if ((await fs.stat(dest.fd)).size !== 0) {
          throw new Error('该文件已有内容，请用新文件名导出');
        }
        await fs.copyFile(archive, dest.fd);
        if ((await fs.stat(dest.fd)).size !== (await fs.stat(archive)).size) {
          throw new Error('备份文件写入不完整');
        }
        await fs.fsync(dest.fd);
      } finally {
        await fs.close(dest.fd);
      }
      let savedName = options.newFileNames[0];
      let folder = '';
      try {
        const saved = new fileUri.FileUri(uris[0]);
        savedName = saved.name || savedName;
        folder = new fileUri.FileUri(saved.getFullDirectoryUri()).name;
      } catch (_e) {}
      const location = folder ? `「${folder}」中的 ${savedName}` : `所选目录，文件名为 ${savedName}`;
      return skippedPhotos > 0
        ? `${location}。有 ${skippedPhotos} 张照片缺失或损坏，已跳过，关联记录已备份。`
        : location;
    } finally {
      BackupStore.removeStage(stage);
    }
  }

  static async selectBackup(context: common.UIAbilityContext): Promise<PreparedBackup | null> {
    const options = new picker.DocumentSelectOptions();
    options.maxSelectNumber = 1;
    options.fileSuffixFilters = ['拾物记备份|.zip'];
    const uris = await new picker.DocumentViewPicker(context).select(options);
    if (uris.length === 0) {
      return null;
    }
    const stage = BackupStore.createStage(context);
    try {
      const source = await fs.open(uris[0], fs.OpenMode.READ_ONLY);
      try {
        const zip = new BackupZip(source.fd);
        const manifestBytes = await zip.readEntry(MANIFEST_NAME);
        let manifest: BackupManifest;
        try {
          manifest = JSON.parse(decodeBackupText(manifestBytes)) as BackupManifest;
        } catch (_e) {
          throw new Error('备份记录无法读取');
        }
        if (!manifest || manifest.format !== BACKUP_FORMAT || manifest.version !== 1 ||
          !Number.isSafeInteger(manifest.createdAt) || manifest.createdAt <= 0 ||
          !Number.isFinite(new Date(manifest.createdAt).getTime())) {
          throw new Error('备份版本或日期无效');
        }
        validateData(manifest.data);
        let photoCount = 0;
        for (let i = 0; i < manifest.data.items.length; i++) {
          const name = manifest.data.items[i].photoPath;
          if (!name) {
            continue;
          }
          if (name !== `photo_${i}.jpg` && name !== `photo_${i}.png` && name !== `cut_${i}.png`) {
            throw new Error('备份中的照片名称无效');
          }
          const bytes = await zip.readEntry(name);
          checkPhoto(bytes, name);
          const photo = await fs.open(`${stage}/${name}`, fs.OpenMode.CREATE | fs.OpenMode.WRITE_ONLY);
          try {
            await writeBackupBytes(photo.fd, bytes);
            await fs.fsync(photo.fd);
          } finally {
            await fs.close(photo.fd);
          }
          photoCount++;
        }
        await zip.finish(true);
        return {
          stagingDir: stage,
          manifest,
          recordCount: manifest.data.items.length + manifest.data.subs.length + manifest.data.fresh.length,
          photoCount,
          dateLabel: formatDate(new Date(manifest.createdAt))
        };
      } finally {
        await fs.close(source.fd);
      }
    } catch (error) {
      BackupStore.removeStage(stage);
      throw new Error(error instanceof Error ? error.message : '备份文件处理失败');
    }
  }

  static async restore(context: common.Context, backup: PreparedBackup): Promise<AppData> {
    const data = JSON.parse(JSON.stringify(backup.manifest.data)) as AppData;
    // Keep the current photos available until the replacement records are on disk.
    const dir = `${context.filesDir}/photos`;
    const exists = fs.accessSync(dir);
    const oldFiles = exists ? fs.listFileSync(dir) : [];
    if (!exists && backup.photoCount > 0) {
      fs.mkdirSync(dir);
    }
    const photoPrefix = backup.stagingDir.slice(backup.stagingDir.lastIndexOf('/') + 1);
    const moved: string[] = [];
    try {
      for (let i = 0; i < data.items.length; i++) {
        const name = data.items[i].photoPath;
        if (!name) {
          continue;
        }
        const prefix = isCutoutPhoto(name) ? 'cut' : 'img';
        const path = `${dir}/${prefix}_${photoPrefix}_${name}`;
        fs.renameSync(`${backup.stagingDir}/${name}`, path);
        moved.push(path);
        data.items[i].photoPath = fileUri.getUriFromPath(path);
      }
      await DataStore.replaceData(context, data);
    } catch (error) {
      moved.forEach((path: string) => removePhoto(path));
      throw new Error(error instanceof Error ? error.message : '备份文件处理失败');
    }
    oldFiles.forEach((name: string) => removePhoto(`${dir}/${name}`));
    return data;
  }
}
