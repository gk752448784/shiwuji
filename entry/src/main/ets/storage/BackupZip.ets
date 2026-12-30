import { fileIo as fs } from '@kit.CoreFileKit';
import { util } from '@kit.ArkTS';
import {
  buildZipEndRecord,
  buildZipEntryHeader,
  checkEntrySize,
  crc32,
  END_SIZE,
  LOCAL_SIZE,
  MAX_ZIP_OFFSET,
  sameBytes,
  ZipEntry
} from './ZipCodec';

export function encodeBackupText(text: string): Uint8Array {
  return util.TextEncoder.create().encodeInto(text);
}

export function decodeBackupText(bytes: Uint8Array): string {
  return util.TextDecoder.create('utf-8', { fatal: true }).decodeToString(bytes);
}

async function readBytes(fd: number, size: number): Promise<Uint8Array> {
  const bytes = new Uint8Array(size);
  let done = await fs.read(fd, bytes.buffer);
  while (done < size) {
    const remaining = new Uint8Array(size - done);
    const count = await fs.read(fd, remaining.buffer);
    if (count <= 0) {
      throw new Error('备份文件不完整');
    }
    bytes.set(remaining.subarray(0, count), done);
    done += count;
  }
  return bytes;
}

export async function writeBackupBytes(fd: number, bytes: Uint8Array): Promise<void> {
  const source = bytes.byteOffset === 0 && bytes.byteLength === bytes.buffer.byteLength
    ? bytes.buffer : bytes.buffer.slice(bytes.byteOffset, bytes.byteOffset + bytes.byteLength);
  let done = 0;
  while (done < bytes.length) {
    const count = await fs.write(fd, done === 0 ? source : source.slice(done));
    if (count <= 0) {
      throw new Error('文件写入不完整');
    }
    done += count;
  }
}

export async function readBackupPhoto(uri: string): Promise<Uint8Array> {
  const file = await fs.open(uri, fs.OpenMode.READ_ONLY);
  try {
    const size = (await fs.stat(file.fd)).size;
    checkEntrySize(size);
    return await readBytes(file.fd, size);
  } finally {
    await fs.close(file.fd);
  }
}

// Backups use the ZIP stored method because JPEG and PNG are already compressed.
// The reader accepts the layout emitted here and validates every byte without extracting paths from the archive.
export class BackupZip {
  private entries: ZipEntry[] = [];
  private position: number = 0;
  private fd: number;

  constructor(fd: number) {
    this.fd = fd;
  }

  async writeEntry(name: string, bytes: Uint8Array): Promise<void> {
    checkEntrySize(bytes.length);
    const entry: ZipEntry = { name, size: bytes.length, crc: crc32(bytes), offset: this.position };
    const header = buildZipEntryHeader(entry, encodeBackupText(name), false);
    this.record(entry, header.length);
    await writeBackupBytes(this.fd, header);
    await writeBackupBytes(this.fd, bytes);
  }

  async readEntry(name: string): Promise<Uint8Array> {
    const nameBytes = encodeBackupText(name);
    const header = await readBytes(this.fd, LOCAL_SIZE + nameBytes.length);
    const view = new DataView(header.buffer);
    const entry: ZipEntry = {
      name, size: view.getUint32(18, true), crc: view.getUint32(14, true), offset: this.position
    };
    if (!sameBytes(header, buildZipEntryHeader(entry, nameBytes, false))) {
      throw new Error('备份文件格式无效或缺少文件');
    }
    checkEntrySize(entry.size);
    this.record(entry, header.length);
    const bytes = await readBytes(this.fd, entry.size);
    if (crc32(bytes) !== entry.crc) {
      throw new Error('备份文件校验失败');
    }
    return bytes;
  }

  private record(entry: ZipEntry, headerSize: number): void {
    const end = this.position + headerSize + entry.size;
    if (end >= MAX_ZIP_OFFSET || this.entries.length >= 0xFFFE) {
      throw new Error('备份文件过大');
    }
    this.entries.push(entry);
    this.position = end;
  }

  async finish(verifying: boolean): Promise<void> {
    let centralSize = 0;
    for (let i = 0; i < this.entries.length; i++) {
      const e = this.entries[i];
      const header = buildZipEntryHeader(e, encodeBackupText(e.name), true);
      centralSize += header.length;
      await this.finishPart(verifying, header);
    }
    const end = buildZipEndRecord(this.entries.length, centralSize, this.position);
    await this.finishPart(verifying, end);
    if (verifying && (await fs.stat(this.fd)).size !== this.position + centralSize + END_SIZE) {
      throw new Error('备份文件包含多余内容');
    }
  }

  private async finishPart(verifying: boolean, bytes: Uint8Array): Promise<void> {
    if (verifying) {
      if (!sameBytes(await readBytes(this.fd, bytes.length), bytes)) {
        throw new Error('备份文件目录损坏');
      }
    } else {
      await writeBackupBytes(this.fd, bytes);
    }
  }
}
