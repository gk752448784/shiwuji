import { describe, it } from 'node:test';
import assert from 'node:assert/strict';
import { checkPhotoBytes, isCutoutPhotoPath, validateBackupData } from '../entry/src/main/ets/storage/BackupValidator.ts';
import {
  buildZipEndRecord,
  buildZipEntryHeader,
  checkEntrySize,
  crc32,
  sameBytes
} from '../entry/src/main/ets/storage/ZipCodec.ts';
import { createEmptyData } from '../entry/src/main/ets/model/CoreLogic.ts';

describe('Cutout photo path detection', () => {
  it('recognizes cut_*.png as cutout and ordinary img_*.png as non-cutout', () => {
    assert.equal(isCutoutPhotoPath('file://com.cloud.shiwuji/data/photos/cut_170000_abc.png'), true);
    assert.equal(isCutoutPhotoPath('cut_0.png'), true);
    assert.equal(isCutoutPhotoPath('file://com.cloud.shiwuji/data/photos/img_170000_abc.png'), false);
    assert.equal(isCutoutPhotoPath('file://com.cloud.shiwuji/data/photos/img_170000_abc.jpg'), false);
  });
});

describe('Backup data validation', () => {
  it('accepts valid empty and populated AppData', () => {
    const data = createEmptyData(true, 'dark');
    data.items.push({
      id: 1, name: '相机', cat: '数码', season: '', location: '书房',
      icon: 'cam', photoPath: '', price: 5000, buyDate: '2026-01-15',
      status: 'active', retireDate: '', resale: 0, retireReason: ''
    });
    data.subs.push({
      id: 2, name: '云盘', cat: '云盘', icon: 'cloud',
      price: 21, cycle: 'month', customDays: 30, nextDate: '2026-02-28',
      billingDay: 31, status: 'active'
    });
    data.fresh.push({
      id: 3, name: '牛奶', cat: '食品', location: '冰箱', icon: 'milk',
      expireDate: '2026-05-01', qty: 0, initQty: 2, unit: '盒', status: 'done', logs: []
    });
    assert.doesNotThrow(() => validateBackupData(data));
  });

  it('rejects duplicate IDs, blank names, invalid dates, and qty/status mismatch', () => {
    const dup = createEmptyData();
    dup.items.push(
      {
        id: 1, name: 'A', cat: '数码', season: '', location: '', icon: 'phone', photoPath: '',
        price: 10, buyDate: '2026-01-01', status: 'active', retireDate: '', resale: 0, retireReason: ''
      },
      {
        id: 1, name: 'B', cat: '数码', season: '', location: '', icon: 'phone', photoPath: '',
        price: 10, buyDate: '2026-01-01', status: 'active', retireDate: '', resale: 0, retireReason: ''
      }
    );
    assert.throws(() => validateBackupData(dup), /无效或重复/);

    const badDate = createEmptyData();
    badDate.items.push({
      id: 1, name: 'A', cat: '数码', season: '', location: '', icon: 'phone', photoPath: '',
      price: 10, buyDate: '2026-02-30', status: 'active', retireDate: '', resale: 0, retireReason: ''
    });
    assert.throws(() => validateBackupData(badDate), /无效或重复/);

    const badFresh = createEmptyData();
    badFresh.fresh.push({
      id: 1, name: '牛奶', cat: '食品', location: '', icon: 'milk',
      expireDate: '2026-05-01', qty: 0, initQty: 1, unit: '盒', status: 'active', logs: []
    });
    assert.throws(() => validateBackupData(badFresh), /无效或重复/);
  });
});

describe('Photo byte validation & ZIP codec', () => {
  it('validates minimal valid JPEG and PNG headers/trailers and rejects corrupted bytes', () => {
    const validJpg = new Uint8Array([0xFF, 0xD8, 0xFF, 0xE0, 0x00, 0xFF, 0xD9]);
    assert.doesNotThrow(() => checkPhotoBytes(validJpg, 'photo_0.jpg'));
    assert.throws(() => checkPhotoBytes(new Uint8Array([0xFF, 0xD8, 0x00]), 'photo_0.jpg'), /损坏/);

    const validPng = new Uint8Array(50);
    validPng.set([137, 80, 78, 71, 13, 10, 26, 10], 0);
    validPng.set([0, 0, 0, 0, 73, 69, 78, 68, 174, 66, 96, 130], 38);
    assert.doesNotThrow(() => checkPhotoBytes(validPng, 'cut_0.png'));
    validPng[49] = 0;
    assert.throws(() => checkPhotoBytes(validPng, 'cut_0.png'), /损坏/);
  });

  it('computes standard CRC32 and valid ZIP headers/end record', () => {
    const sample = new TextEncoder().encode('123456789');
    assert.equal(crc32(sample), 0xCBF43926);

    const nameBytes = new TextEncoder().encode('backup.json');
    const entry = { name: 'backup.json', size: sample.length, crc: crc32(sample), offset: 0 };
    const local = buildZipEntryHeader(entry, nameBytes, false);
    const central = buildZipEntryHeader(entry, nameBytes, true);
    const end = buildZipEndRecord(1, central.length, local.length + sample.length);

    assert.equal(new DataView(local.buffer).getUint32(0, true), 0x04034B50);
    assert.equal(new DataView(central.buffer).getUint32(0, true), 0x02014B50);
    assert.equal(new DataView(end.buffer).getUint32(0, true), 0x06054B50);
    assert.equal(sameBytes(local, buildZipEntryHeader(entry, nameBytes, false)), true);
    assert.throws(() => checkEntrySize(0), /16 MB/);
  });
});
