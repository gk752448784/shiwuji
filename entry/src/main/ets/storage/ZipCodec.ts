export const MAX_ENTRY_SIZE = 16 * 1024 * 1024;
export const LOCAL_SIZE = 30;
export const CENTRAL_SIZE = 46;
export const END_SIZE = 22;
export const MAX_ZIP_OFFSET = 0xFFFFFFFF;

export interface ZipEntry {
  name: string;
  size: number;
  crc: number;
  offset: number;
}

const crcTable = new Uint32Array(256);
for (let i = 0; i < crcTable.length; i++) {
  let value = i;
  for (let bit = 0; bit < 8; bit++) {
    value = (value & 1) !== 0 ? 0xEDB88320 ^ (value >>> 1) : value >>> 1;
  }
  crcTable[i] = value;
}

export function crc32(bytes: Uint8Array): number {
  let value = 0xFFFFFFFF;
  for (let i = 0; i < bytes.length; i++) {
    value = crcTable[(value ^ bytes[i]) & 0xFF] ^ (value >>> 8);
  }
  return (value ^ 0xFFFFFFFF) >>> 0;
}

export function sameBytes(left: Uint8Array, right: Uint8Array): boolean {
  return left.length === right.length && left.every((value: number, index: number) => value === right[index]);
}

export function checkEntrySize(size: number): void {
  if (size <= 0 || size > MAX_ENTRY_SIZE) {
    throw new Error('备份中的单个文件为空或超过 16 MB');
  }
}

export function buildZipEntryHeader(entry: ZipEntry, nameBytes: Uint8Array, central: boolean): Uint8Array {
  const headerSize = central ? CENTRAL_SIZE : LOCAL_SIZE;
  const bytes = new Uint8Array(headerSize + nameBytes.length);
  const view = new DataView(bytes.buffer);
  const offset = central ? 2 : 0;
  view.setUint32(0, central ? 0x02014B50 : 0x04034B50, true);
  if (central) {
    view.setUint16(4, 20, true);
  }
  view.setUint16(4 + offset, 20, true);
  view.setUint16(12 + offset, 0x21, true);
  view.setUint32(14 + offset, entry.crc, true);
  view.setUint32(18 + offset, entry.size, true);
  view.setUint32(22 + offset, entry.size, true);
  view.setUint16(26 + offset, nameBytes.length, true);
  if (central) {
    view.setUint32(42, entry.offset, true);
  }
  bytes.set(nameBytes, headerSize);
  return bytes;
}

export function buildZipEndRecord(entryCount: number, centralSize: number, centralOffset: number): Uint8Array {
  const end = new Uint8Array(END_SIZE);
  const view = new DataView(end.buffer);
  view.setUint32(0, 0x06054B50, true);
  view.setUint16(8, entryCount, true);
  view.setUint16(10, entryCount, true);
  view.setUint32(12, centralSize, true);
  view.setUint32(16, centralOffset, true);
  return end;
}
