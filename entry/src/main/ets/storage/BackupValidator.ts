import type { AppData, FreshLog, FreshRecord, ItemRecord, SubRecord } from '../model/CoreLogic';

function isValidBackupDate(value: string): boolean {
  if (typeof value !== 'string' || !/^\d{4}-\d{2}-\d{2}$/.test(value)) {
    return false;
  }
  const parts = value.split('-');
  const y = parseInt(parts[0], 10);
  const m = parseInt(parts[1], 10);
  const d = parseInt(parts[2], 10);
  const dt = new Date(y, m - 1, d);
  const mm = dt.getMonth() + 1;
  const dd = dt.getDate();
  return dt.getFullYear() === y && mm === m && dd === d;
}

export function isCutoutPhotoPath(path: string): boolean {
  return /(^|\/)cut_[a-zA-Z0-9_-]+\.png$/i.test(path);
}

function validBase(id: number, name: string, category: string, icon: string, seen: Set<number>): boolean {
  if (!Number.isSafeInteger(id) || id < 0 || seen.has(id) || typeof name !== 'string' ||
    name.trim().length === 0 || typeof category !== 'string' || typeof icon !== 'string') {
    return false;
  }
  seen.add(id);
  return true;
}

function validItem(item: ItemRecord, seen: Set<number>): boolean {
  return !!item && validBase(item.id, item.name, item.cat, item.icon, seen) &&
    typeof item.season === 'string' && typeof item.location === 'string' && typeof item.photoPath === 'string' &&
    Number.isFinite(item.price) && item.price >= 0 && Number.isFinite(item.resale) && item.resale >= 0 &&
    isValidBackupDate(item.buyDate) && (item.status === 'active' || item.status === 'retired') &&
    (item.retireDate === '' || isValidBackupDate(item.retireDate)) && typeof item.retireReason === 'string';
}

function validSub(sub: SubRecord, seen: Set<number>): boolean {
  return !!sub && validBase(sub.id, sub.name, sub.cat, sub.icon, seen) &&
    Number.isFinite(sub.price) && sub.price > 0 && isValidBackupDate(sub.nextDate) &&
    ['week', 'month', 'quarter', 'year', 'custom'].includes(sub.cycle) &&
    Number.isSafeInteger(sub.customDays) && sub.customDays > 0 &&
    (sub.billingDay === undefined ||
      (Number.isInteger(sub.billingDay) && sub.billingDay >= 1 && sub.billingDay <= 31)) &&
    (sub.status === 'active' || sub.status === 'stopped');
}

function validFresh(fresh: FreshRecord, seen: Set<number>): boolean {
  return !!fresh && validBase(fresh.id, fresh.name, fresh.cat, fresh.icon, seen) &&
    typeof fresh.location === 'string' && typeof fresh.unit === 'string' && isValidBackupDate(fresh.expireDate) &&
    Number.isSafeInteger(fresh.qty) && fresh.qty >= 0 && Number.isSafeInteger(fresh.initQty) && fresh.initQty > 0 &&
    (fresh.qty === 0 ? fresh.status === 'done' : fresh.status === 'active') &&
    Array.isArray(fresh.logs) && fresh.logs.every((log: FreshLog) =>
      !!log && typeof log.text === 'string' && typeof log.time === 'string');
}

export function validateBackupData(data: AppData): void {
  if (!data || data.version !== 1 || typeof data.privacyAccepted !== 'boolean' ||
    !['system', 'light', 'dark'].includes(data.themeMode) ||
    (data.avatarId !== undefined && !['cat', 'dog', 'bear', 'pig', 'tiger', 'bunny'].includes(data.avatarId)) ||
    !Array.isArray(data.items) || !Array.isArray(data.subs) || !Array.isArray(data.fresh)) {
    throw new Error('备份记录格式无效');
  }
  const items = new Set<number>();
  const subs = new Set<number>();
  const fresh = new Set<number>();
  if (!data.items.every((item: ItemRecord) => validItem(item, items)) ||
    !data.subs.every((sub: SubRecord) => validSub(sub, subs)) ||
    !data.fresh.every((record: FreshRecord) => validFresh(record, fresh))) {
    throw new Error('备份包含无效或重复的记录');
  }
}

export function checkPhotoBytes(bytes: Uint8Array, name: string): void {
  const png = name.endsWith('.png');
  const pngHeader = [137, 80, 78, 71, 13, 10, 26, 10];
  const pngEnd = [0, 0, 0, 0, 73, 69, 78, 68, 174, 66, 96, 130];
  const valid = png
    ? bytes.length >= 45 && pngHeader.every((value: number, index: number) => bytes[index] === value) &&
      pngEnd.every((value: number, index: number) => bytes[bytes.length - pngEnd.length + index] === value)
    : bytes.length > 4 && bytes[0] === 255 && bytes[1] === 216 &&
      bytes[bytes.length - 2] === 255 && bytes[bytes.length - 1] === 217;
  if (!valid) {
    throw new Error('备份包含损坏的照片');
  }
}
