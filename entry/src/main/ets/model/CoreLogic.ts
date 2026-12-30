export type ItemStatus = 'active' | 'retired';
export type SubStatus = 'active' | 'stopped';
export type SubCycle = 'week' | 'month' | 'quarter' | 'year' | 'custom';
export type FreshStatus = 'active' | 'done';
export type ThemeMode = 'system' | 'light' | 'dark';
export type AvatarId = 'cat' | 'dog' | 'bear' | 'pig' | 'tiger' | 'bunny';

export interface AvatarOption {
  id: AvatarId;
  label: string;
}

export const AVATAR_OPTIONS: AvatarOption[] = [
  { id: 'cat', label: '小猫' },
  { id: 'dog', label: '小狗' },
  { id: 'bear', label: '小熊' },
  { id: 'pig', label: '小猪' },
  { id: 'tiger', label: '小老虎' },
  { id: 'bunny', label: '小兔' }
];

export interface ItemRecord {
  id: number;
  name: string;
  cat: string;
  season: string;
  location: string;
  icon: string;
  photoPath: string;
  price: number;
  buyDate: string;
  status: ItemStatus;
  retireDate: string;
  resale: number;
  retireReason: string;
}

export interface SubRecord {
  id: number;
  name: string;
  cat: string;
  icon: string;
  price: number;
  cycle: SubCycle;
  customDays: number;
  nextDate: string;
  billingDay?: number;
  status: SubStatus;
}

export interface FreshLog {
  text: string;
  time: string;
}

export interface FreshRecord {
  id: number;
  name: string;
  cat: string;
  location: string;
  icon: string;
  expireDate: string;
  qty: number;
  initQty: number;
  unit: string;
  status: FreshStatus;
  logs: FreshLog[];
}

export interface AppData {
  version: number;
  privacyAccepted: boolean;
  themeMode: ThemeMode;
  avatarId?: AvatarId;
  items: ItemRecord[];
  subs: SubRecord[];
  fresh: FreshRecord[];
}

export interface ItemStats {
  days: number;
  hasPrice: boolean;
  net: number;
  daily: number;
}

export interface SubStats {
  cycleDays: number;
  daily: number;
  monthly: number;
  left: number;
}

export interface FreshBucket {
  left: number;
  bucket: 'expired' | 'soon' | 'fresh';
  label: string;
}

export interface ReminderItem {
  kind: 'fresh' | 'sub';
  id: number;
  name: string;
  icon: string;
  left: number;
  tag: string;
  level: 'danger' | 'warn' | 'fresh';
  meta: string;
  location: string;
  qty: number;
}

export interface SummaryData {
  activeItems: ItemRecord[];
  activeSubs: SubRecord[];
  activeFresh: FreshRecord[];
  clothCount: number;
  itemTotal: number;
  itemDaily: number;
  subMonthly: number;
  subDaily: number;
  totalDaily: number;
  reminders: ReminderItem[];
}

export interface WidgetRowData {
  kind: 'fresh' | 'sub';
  id: number;
  name: string;
  tag: string;
  level: string;
}

export interface WidgetPayload {
  totalDailyText: string;
  subMonthlyText: string;
  topAlertText: string;
  topAlertLevel: string;
  topAlertKind: string;
  topAlertId: number;
  rows: WidgetRowData[];
  hasData: boolean;
  isWide: boolean;
  avatarId: string;
}

export interface IconMatchResult {
  icon: string;
  cat: string;
}

export interface IconItem {
  key: string;
  label: string;
}

export interface IconGroup {
  id: string;
  label: string;
  icons: IconItem[];
}

export interface SubRenewal {
  nextDate: string;
  billingDay?: number;
}

export interface PosterCategoryShare {
  cat: string;
  amount: number;
  percent: number;
  color: string;
}

export interface ArchivePosterData {
  monthLabel: string;
  totalCompanionDays: number;
  longestItem: ItemRecord | null;
  longestDays: number;
  cheapestItem: ItemRecord | null;
  cheapestDaily: number;
  categoryShares: PosterCategoryShare[];
  retiredCount: number;
  retiredResaleTotal: number;
}

export const ITEM_CATS: string[] = ['全部', '衣物', '数码', '家电', '家居', '出行', '运动', '个护', '其他'];
export const ITEM_EDIT_CATS: string[] = ['衣物', '数码', '家电', '家居', '出行', '运动', '个护', '其他'];
export const SUB_CATS: string[] = ['云盘', '影音', 'AI', '音乐', '工具', '会员', '保险', '生活'];
export const FRESH_CATS: string[] = ['食品', '美妆', '日化', '药品', '滤芯', '宠物'];
export const SEASONS: string[] = ['四季', '春夏', '秋冬', '春季', '夏季', '秋季', '冬季'];
export const RETIRE_REASONS: string[] = ['用坏了', '出闲置', '捐赠送人'];

export const ITEM_ICONS: string[] = ['coat', 'shirt', 'shoe', 'bag', 'phone', 'laptop', 'watch', 'headphones', 'car', 'box'];
export const SUB_ICONS: string[] = ['cloud', 'tv', 'spark', 'music', 'shield', 'card', 'home', 'globe'];
export const FRESH_ICONS: string[] = ['milk', 'bottle', 'leaf', 'pill', 'apple', 'bread', 'filter', 'paw'];

export const ICON_GROUPS: IconGroup[] = [
  {
    id: 'tech',
    label: '数码外设',
    icons: [
      { key: 'phone', label: '手机' },
      { key: 'laptop', label: '笔记本' },
      { key: 'tablet', label: '平板' },
      { key: 'watch', label: '手表' },
      { key: 'headphones', label: '耳机' },
      { key: 'cam', label: '相机' },
      { key: 'keyboard', label: '键盘' },
      { key: 'mouse', label: '鼠标' },
      { key: 'monitor', label: '显示器' },
      { key: 'server', label: 'NAS/硬盘' },
      { key: 'router', label: '路由器' },
      { key: 'speaker', label: '音箱' }
    ]
  },
  {
    id: 'auto',
    label: '汽车出行',
    icons: [
      { key: 'car', label: '汽车' },
      { key: 'ev', label: '充电桩' },
      { key: 'fuel', label: '加油' },
      { key: 'scooter', label: '电车/摩托' },
      { key: 'bike', label: '自行车' },
      { key: 'key', label: '车钥匙' },
      { key: 'parking', label: '停车/ETC' },
      { key: 'tent', label: '露营户外' }
    ]
  },
  {
    id: 'sub',
    label: '保险订阅',
    icons: [
      { key: 'shield', label: '保险保障' },
      { key: 'heart', label: '医疗健康' },
      { key: 'home', label: '房产物业' },
      { key: 'card', label: '银行年费' },
      { key: 'doc', label: '保单合同' },
      { key: 'cloud', label: '云盘' },
      { key: 'tv', label: '影音视频' },
      { key: 'music', label: '音乐' },
      { key: 'spark', label: 'AI会员' },
      { key: 'globe', label: '宽带网络' }
    ]
  },
  {
    id: 'cloth',
    label: '穿搭饰品',
    icons: [
      { key: 'coat', label: '外套' },
      { key: 'shirt', label: '上衣' },
      { key: 'pants', label: '裤装' },
      { key: 'shoe', label: '鞋靴' },
      { key: 'bag', label: '包包' },
      { key: 'hat', label: '帽子' },
      { key: 'glasses', label: '眼镜' },
      { key: 'gem', label: '首饰' },
      { key: 'umbrella', label: '伞/配饰' },
      { key: 'luggage', label: '行李箱' }
    ]
  },
  {
    id: 'home',
    label: '家居家电',
    icons: [
      { key: 'lamp', label: '台灯' },
      { key: 'armchair', label: '座椅沙发' },
      { key: 'bed', label: '床品' },
      { key: 'fan', label: '空调风扇' },
      { key: 'washer', label: '洗衣机' },
      { key: 'fridge', label: '冰箱' },
      { key: 'robot', label: '扫地机' },
      { key: 'coffee', label: '咖啡水杯' },
      { key: 'utensils', label: '厨具家电' },
      { key: 'box', label: '收纳通用' }
    ]
  },
  {
    id: 'fresh',
    label: '保鲜兴趣',
    icons: [
      { key: 'milk', label: '奶/饮品' },
      { key: 'bottle', label: '美妆护肤' },
      { key: 'leaf', label: '茶/咖啡豆' },
      { key: 'pill', label: '药品保健' },
      { key: 'apple', label: '果蔬生鲜' },
      { key: 'bread', label: '面包零食' },
      { key: 'filter', label: '滤芯日化' },
      { key: 'paw', label: '宠物' },
      { key: 'book', label: '书籍' },
      { key: 'gamepad', label: '游戏手柄' },
      { key: 'dumbbell', label: '运动健身' },
      { key: 'guitar', label: '乐器' }
    ]
  }
];

export function pad2(n: number): string {
  return n < 10 ? `0${n}` : `${n}`;
}

export function formatDate(d: Date): string {
  return `${d.getFullYear()}-${pad2(d.getMonth() + 1)}-${pad2(d.getDate())}`;
}

export function todayDate(): Date {
  const now = new Date();
  return new Date(now.getFullYear(), now.getMonth(), now.getDate());
}

export function todayStr(): string {
  return formatDate(todayDate());
}

export function parseDateStr(str: string): Date {
  const parts = str.split('-');
  if (parts.length !== 3) {
    return todayDate();
  }
  const y = parseInt(parts[0], 10);
  const m = parseInt(parts[1], 10);
  const d = parseInt(parts[2], 10);
  if (isNaN(y) || isNaN(m) || isNaN(d)) {
    return todayDate();
  }
  return new Date(y, m - 1, d);
}

export function isValidDateStr(value: string): boolean {
  return typeof value === 'string' && /^\d{4}-\d{2}-\d{2}$/.test(value) &&
    formatDate(parseDateStr(value)) === value;
}

export function canAdvanceSubscriptionDays(date: string, days: number): boolean {
  return isValidDateStr(date) && Number.isSafeInteger(days) && days > 0 &&
    days <= diffDays('9999-12-31', date);
}

export function addDaysToStr(str: string, delta: number): string {
  const d = parseDateStr(str);
  d.setDate(d.getDate() + delta);
  return formatDate(d);
}

export function addBillingMonths(str: string, months: number, billingDay: number = parseDateStr(str).getDate()): string {
  const date = parseDateStr(str);
  const year = date.getFullYear();
  const month = date.getMonth() + months;
  const lastDay = new Date(year, month + 1, 0).getDate();
  return formatDate(new Date(year, month, Math.min(billingDay, lastDay)));
}

export function diffDays(aStr: string, bStr: string): number {
  const a = parseDateStr(aStr).getTime();
  const b = parseDateStr(bStr).getTime();
  return Math.round((a - b) / 86400000);
}

export function nowShortTime(): string {
  const n = new Date();
  return `${pad2(n.getMonth() + 1)}/${pad2(n.getDate())} ${pad2(n.getHours())}:${pad2(n.getMinutes())}`;
}

export function formatMoney(val: number): string {
  return val.toFixed(2);
}

export function formatIntMoney(val: number): string {
  const rounded = Math.round(val);
  return rounded.toString().replace(/\B(?=(\d{3})+(?!\d))/g, ',');
}

export function calcItemStats(it: ItemRecord, today: string = todayStr()): ItemStats {
  const end = (it.status === 'retired' && it.retireDate.length > 0) ? it.retireDate : today;
  const days = Math.max(1, diffDays(end, it.buyDate) + 1);
  const hasPrice = it.price > 0;
  const net = it.status === 'retired' ? Math.max(0, it.price - it.resale) : it.price;
  const daily = hasPrice ? net / days : 0;
  return { days, hasPrice, net, daily };
}

export function cycleToDays(cycle: SubCycle, customDays: number): number {
  if (cycle === 'week') {
    return 7;
  }
  if (cycle === 'month') {
    return 30;
  }
  if (cycle === 'quarter') {
    return 91;
  }
  if (cycle === 'year') {
    return 365;
  }
  return Math.max(1, customDays);
}

function billingMonths(cycle: SubCycle): number {
  return cycle === 'month' ? 1 : (cycle === 'quarter' ? 3 : (cycle === 'year' ? 12 : 0));
}

export function calcSubRenewal(sub: SubRecord, today: string = todayStr()): SubRenewal | null {
  if (!isValidDateStr(sub.nextDate)) {
    return null;
  }
  const months = billingMonths(sub.cycle);
  if (months === 0) {
    const base = sub.nextDate < today ? today : sub.nextDate;
    const days = sub.cycle === 'week' ? cycleToDays('week', sub.customDays) : sub.customDays;
    return canAdvanceSubscriptionDays(base, days) ? { nextDate: addDaysToStr(base, days) } : null;
  }

  const scheduled = parseDateStr(sub.nextDate);
  const chosenDay = sub.billingDay;
  const billingDay = chosenDay !== undefined && Number.isInteger(chosenDay) && chosenDay >= 1 && chosenDay <= 31
    ? chosenDay : scheduled.getDate();
  const current = parseDateStr(today);
  const elapsedMonths =
    (current.getFullYear() - scheduled.getFullYear()) * 12 + current.getMonth() - scheduled.getMonth();
  const steps = Math.max(1, Math.floor(elapsedMonths / months));
  const candidate = addBillingMonths(sub.nextDate, steps * months, billingDay);
  const nextDate = candidate > today ? candidate : addBillingMonths(sub.nextDate, (steps + 1) * months, billingDay);
  return isValidDateStr(nextDate) ? { nextDate, billingDay } : null;
}

export function cycleLabel(cycle: SubCycle, customDays: number): string {
  if (cycle === 'week') {
    return '每周';
  }
  if (cycle === 'month') {
    return '每月';
  }
  if (cycle === 'quarter') {
    return '每季';
  }
  if (cycle === 'year') {
    return '每年';
  }
  return `每${Math.max(1, customDays)}天`;
}

export function calcSubStats(s: SubRecord, today: string = todayStr()): SubStats {
  const cycleDays = cycleToDays(s.cycle, s.customDays);
  const months = billingMonths(s.cycle);
  const monthly = months > 0 ? s.price / months : s.price * (30 / cycleDays);
  const daily = monthly / 30;
  const left = diffDays(s.nextDate, today);
  return { cycleDays, daily, monthly, left };
}

export function calcFreshBucket(f: FreshRecord, today: string = todayStr()): FreshBucket {
  const left = diffDays(f.expireDate, today);
  if (left < 0) {
    return { left, bucket: 'expired', label: `已过期 ${Math.abs(left)}天` };
  }
  if (left === 0) {
    return { left, bucket: 'soon', label: '今日到期' };
  }
  if (left <= 7) {
    return { left, bucket: 'soon', label: `剩 ${left}天` };
  }
  return { left, bucket: 'fresh', label: `剩 ${left}天` };
}

export function computeSummary(data: AppData, today: string = todayStr()): SummaryData {
  const activeItems = data.items.filter((i: ItemRecord) => i.status === 'active');
  const activeSubs = data.subs.filter((s: SubRecord) => s.status === 'active');
  const activeFresh = data.fresh.filter((f: FreshRecord) => f.status === 'active');

  let clothCount = 0;
  let itemTotal = 0;
  let itemDaily = 0;
  for (let i = 0; i < activeItems.length; i++) {
    const it = activeItems[i];
    if (it.cat === '衣物') {
      clothCount++;
    }
    itemTotal += it.price;
    itemDaily += calcItemStats(it, today).daily;
  }

  let subMonthly = 0;
  let subDaily = 0;
  for (let i = 0; i < activeSubs.length; i++) {
    const st = calcSubStats(activeSubs[i], today);
    subMonthly += st.monthly;
    subDaily += st.daily;
  }

  const reminders: ReminderItem[] = [];
  for (let i = 0; i < activeFresh.length; i++) {
    const f = activeFresh[i];
    const b = calcFreshBucket(f, today);
    if (b.left <= 14) {
      reminders.push({
        kind: 'fresh',
        id: f.id,
        name: f.name,
        icon: f.icon,
        left: b.left,
        tag: b.label,
        level: b.left < 0 ? 'danger' : (b.left <= 7 ? 'warn' : 'fresh'),
        meta: `${f.cat} · 剩 ${f.qty}${f.unit}`,
        location: f.location,
        qty: f.qty
      });
    }
  }
  for (let i = 0; i < activeSubs.length; i++) {
    const s = activeSubs[i];
    const st = calcSubStats(s, today);
    if (st.left <= 14) {
      let tagText = `${st.left}天后扣费`;
      if (st.left < 0) {
        tagText = `逾期 ${Math.abs(st.left)}天`;
      } else if (st.left === 0) {
        tagText = '今日扣费';
      }
      reminders.push({
        kind: 'sub',
        id: s.id,
        name: s.name,
        icon: s.icon,
        left: st.left,
        tag: tagText,
        level: st.left <= 0 ? 'danger' : 'warn',
        meta: `订阅 · ¥${s.price}`,
        location: '',
        qty: 1
      });
    }
  }
  reminders.sort((a: ReminderItem, b: ReminderItem) => a.left - b.left);

  return {
    activeItems,
    activeSubs,
    activeFresh,
    clothCount,
    itemTotal,
    itemDaily,
    subMonthly,
    subDaily,
    totalDaily: itemDaily + subDaily,
    reminders
  };
}

export function buildWidgetPayload(data: AppData, isWide: boolean = false, today: string = todayStr()): WidgetPayload {
  const sum = computeSummary(data, today);
  const hasData = data.items.length > 0 || data.subs.length > 0 || data.fresh.length > 0;
  const rows: WidgetRowData[] = [];
  const limit = Math.min(3, sum.reminders.length);
  for (let i = 0; i < limit; i++) {
    const r = sum.reminders[i];
    rows.push({ kind: r.kind, id: r.id, name: r.name, tag: r.tag, level: r.level });
  }
  let topAlertText = '近期一切新鲜';
  let topAlertLevel = 'fresh';
  let topAlertKind = '';
  let topAlertId = -1;
  if (sum.reminders.length > 0) {
    const first = sum.reminders[0];
    topAlertText = `${first.name} · ${first.tag}`;
    topAlertLevel = first.level;
    topAlertKind = first.kind;
    topAlertId = first.id;
  }
  return {
    totalDailyText: `¥${formatMoney(sum.totalDaily)}`,
    subMonthlyText: `月订阅 ¥${formatMoney(sum.subMonthly)}`,
    topAlertText,
    topAlertLevel,
    topAlertKind,
    topAlertId,
    rows,
    hasData,
    isWide,
    avatarId: data.avatarId ? data.avatarId : 'cat'
  };
}

export function autoMatchIcon(text: string): IconMatchResult | null {
  const t = text.toLowerCase();
  if (/车险|保险|重疾|医保|意外险|保单/.test(text)) { return { icon: 'shield', cat: '保险' }; }
  if (/医疗|体检|牙科|医院/.test(text)) { return { icon: 'heart', cat: '保险' }; }
  if (/物业|房贷|房租|水电|燃气/.test(text)) { return { icon: 'home', cat: '生活' }; }
  if (/银行|信用卡|年费/.test(text)) { return { icon: 'card', cat: '生活' }; }
  if (/宽带|网费|话费|流量|vps|域名|代理|机场/.test(t)) { return { icon: 'globe', cat: '生活' }; }
  if (/汽车|轿车|suv|问界|理想|蔚来|特斯拉|比亚迪|小米su7|油车|电车/.test(t)) { return { icon: 'car', cat: '出行' }; }
  if (/充电桩|家充/.test(text)) { return { icon: 'ev', cat: '出行' }; }
  if (/停车|etc|车位/.test(t)) { return { icon: 'parking', cat: '生活' }; }
  if (/自行车|公路车|山地车|单车/.test(text)) { return { icon: 'bike', cat: '出行' }; }
  if (/摩托|电动两轮|九号|小牛|雅迪/.test(text)) { return { icon: 'scooter', cat: '出行' }; }
  if (/行李箱|拉杆箱|登机箱/.test(text)) { return { icon: 'luggage', cat: '出行' }; }
  if (/帐篷|露营|天幕/.test(text)) { return { icon: 'tent', cat: '运动' }; }
  if (/手表|watch|gt\d|手环/.test(t)) { return { icon: 'watch', cat: '数码' }; }
  if (/nas|硬盘|存储|固态|ssd/.test(t)) { return { icon: 'server', cat: '数码' }; }
  if (/相机|镜头|微单|索尼|富士|佳能|尼康|大疆|gopro/.test(t)) { return { icon: 'cam', cat: '数码' }; }
  if (/键盘/.test(text)) { return { icon: 'keyboard', cat: '数码' }; }
  if (/鼠标/.test(text)) { return { icon: 'mouse', cat: '数码' }; }
  if (/显示器|屏幕/.test(text)) { return { icon: 'monitor', cat: '数码' }; }
  if (/路由器|wifi|光猫/.test(t)) { return { icon: 'router', cat: '数码' }; }
  if (/音箱|音响/.test(text)) { return { icon: 'speaker', cat: '数码' }; }
  if (/平板|ipad|matepad/.test(t)) { return { icon: 'tablet', cat: '数码' }; }
  if (/手柄|switch|ps5|xbox|游戏/.test(t)) { return { icon: 'gamepad', cat: '数码' }; }
  if (/扫地|洗地机|吸尘器/.test(text)) { return { icon: 'robot', cat: '家电' }; }
  if (/冰箱|冰柜/.test(text)) { return { icon: 'fridge', cat: '家电' }; }
  if (/洗衣机|烘干机/.test(text)) { return { icon: 'washer', cat: '家电' }; }
  if (/空调|风扇|空气净化/.test(text)) { return { icon: 'fan', cat: '家电' }; }
  if (/台灯|落地灯|灯/.test(text)) { return { icon: 'lamp', cat: '家居' }; }
  if (/沙发|椅子|人体工学椅|凳/.test(text)) { return { icon: 'armchair', cat: '家居' }; }
  if (/床|床垫|被子|枕头/.test(text)) { return { icon: 'bed', cat: '家居' }; }
  if (/咖啡机|保温杯|水杯|马克杯/.test(text)) { return { icon: 'coffee', cat: '家居' }; }
  if (/锅|电饭煲|微波炉|烤箱|空气炸锅/.test(text)) { return { icon: 'utensils', cat: '家电' }; }
  if (/大衣|外套|羽绒|夹克|风衣/.test(text)) { return { icon: 'coat', cat: '衣物' }; }
  if (/裤|牛仔|裙/.test(text)) { return { icon: 'pants', cat: '衣物' }; }
  if (/衣|衫|t恤|卫衣|毛衣/.test(t)) { return { icon: 'shirt', cat: '衣物' }; }
  if (/鞋|靴/.test(text)) { return { icon: 'shoe', cat: '衣物' }; }
  if (/帽/.test(text)) { return { icon: 'hat', cat: '衣物' }; }
  if (/眼镜|墨镜/.test(text)) { return { icon: 'glasses', cat: '个护' }; }
  if (/项链|戒指|手链|耳环|首饰|金/.test(text)) { return { icon: 'gem', cat: '个护' }; }
  if (/伞/.test(text)) { return { icon: 'umbrella', cat: '衣物' }; }
  if (/包|围巾/.test(text)) { return { icon: 'bag', cat: '衣物' }; }
  if (/手机|iphone|mate|pura/.test(t)) { return { icon: 'phone', cat: '数码' }; }
  if (/电脑|笔记本|mac/.test(t)) { return { icon: 'laptop', cat: '数码' }; }
  if (/耳机|airpods|freeclip|freebuds/.test(t)) { return { icon: 'headphones', cat: '数码' }; }
  if (/哑铃|跑步机|瑜伽|球拍|健身/.test(text)) { return { icon: 'dumbbell', cat: '运动' }; }
  if (/吉他|钢琴|尤克里里|乐器/.test(text)) { return { icon: 'guitar', cat: '其他' }; }
  if (/云|icloud|网盘/.test(t)) { return { icon: 'cloud', cat: '云盘' }; }
  if (/视频|会员|b站|爱奇艺|腾讯|优酷|netflix/.test(t)) { return { icon: 'tv', cat: '影音' }; }
  if (/ai|gpt|claude|gemini/.test(t)) { return { icon: 'spark', cat: 'AI' }; }
  if (/音乐|网易云|spotify|qq音乐/.test(t)) { return { icon: 'music', cat: '音乐' }; }
  if (/猫粮|狗粮|猫砂|驱虫|宠物/.test(text)) { return { icon: 'paw', cat: '宠物' }; }
  if (/滤芯|净水/.test(text)) { return { icon: 'filter', cat: '滤芯' }; }
  if (/苹果|水果|蔬菜|生鲜|鸡蛋|肉/.test(text)) { return { icon: 'apple', cat: '食品' }; }
  if (/面包|吐司|零食|饼干|蛋糕/.test(text)) { return { icon: 'bread', cat: '食品' }; }
  if (/奶|酸奶|饮料/.test(text)) { return { icon: 'milk', cat: '食品' }; }
  if (/防晒|面霜|护肤|洗发|精华|乳液|香水|口红/.test(text)) { return { icon: 'bottle', cat: '美妆' }; }
  if (/药|维生|胶囊|益生菌/.test(text)) { return { icon: 'pill', cat: '药品' }; }
  if (/咖啡|茶|豆/.test(text)) { return { icon: 'leaf', cat: '食品' }; }
  return null;
}

export function reorderBySubset<T extends { id: number }>(
  fullList: T[],
  filtered: T[],
  from: number,
  to: number
): T[] | null {
  if (from < 0 || to < 0 || from >= filtered.length || to >= filtered.length || from === to) {
    return null;
  }
  const idSet = new Set<number>(filtered.map((x: T) => x.id));
  const reordered = filtered.slice();
  const moved = reordered.splice(from, 1)[0];
  reordered.splice(to, 0, moved);
  const next = fullList.slice();
  let idx = 0;
  for (let i = 0; i < next.length; i++) {
    if (idSet.has(next[i].id)) {
      next[i] = reordered[idx++];
    }
  }
  return next;
}

export function calcRetirePreviewSummary(
  buyDateStr: string,
  priceStr: string,
  retireDateStr: string,
  retireReason: string,
  resaleStr: string,
  today: string = todayStr()
): string {
  const end = retireDateStr.length > 0 ? retireDateStr : today;
  const days = Math.max(1, diffDays(end, buyDateStr) + 1);
  const price = parseFloat(priceStr);
  if (isNaN(price) || price <= 0) {
    return `陪伴 ${days} 天`;
  }
  const resaleNum = retireReason === '出闲置' ? parseFloat(resaleStr) : 0;
  const safeResale = (!isNaN(resaleNum) && resaleNum > 0) ? resaleNum : 0;
  const net = Math.max(0, price - safeResale);
  return `陪伴 ${days} 天 · 净折 ¥${formatIntMoney(net)} · ¥${formatMoney(net / days)}/天`;
}

export function getShowcaseItems(activeItems: ItemRecord[], today: string = todayStr()): ItemRecord[] {
  return activeItems
    .slice()
    .sort((a: ItemRecord, b: ItemRecord) => calcItemStats(b, today).days - calcItemStats(a, today).days)
    .slice(0, 3);
}

export function buildCompanionWhispers(summary: SummaryData, today: string = todayStr()): string[] {
  const list: string[] = [];
  if (summary.reminders.length > 0 && summary.reminders[0].left <= 3) {
    const r = summary.reminders[0];
    list.push(`「${r.name}」${r.tag}，记得顺手看看它哦`);
  }

  const showcase = getShowcaseItems(summary.activeItems, today);
  if (showcase.length > 0) {
    const top = showcase[0];
    const st = calcItemStats(top, today);
    if (st.hasPrice && st.days >= 30) {
      list.push(`「${top.name}」已陪你 ${st.days} 天，日均仅 ¥${formatMoney(st.daily)}，真正物尽其用啦`);
    } else if (st.days >= 30) {
      list.push(`「${top.name}」已安静陪你 ${st.days} 天，好物越用越顺手`);
    } else if (st.hasPrice) {
      list.push(`「${top.name}」已陪你 ${st.days} 天，目前日均 ¥${formatMoney(st.daily)}`);
    } else {
      list.push(`「${top.name}」已入列第 ${st.days} 天，认真打理生活里的每件小物`);
    }
  }

  const priced = summary.activeItems.filter((it: ItemRecord) => it.price > 0);
  if (priced.length >= 2) {
    const sortedByDaily = priced.slice().sort(
      (a: ItemRecord, b: ItemRecord) => calcItemStats(a, today).daily - calcItemStats(b, today).daily
    );
    const best = sortedByDaily[0];
    if (showcase.length === 0 || best.id !== showcase[0].id) {
      list.push(`日均最省的是「${best.name}」，每天只要 ¥${formatMoney(calcItemStats(best, today).daily)}`);
    }
  }

  if (summary.activeItems.length >= 2) {
    let totalDays = 0;
    for (let i = 0; i < summary.activeItems.length; i++) {
      totalDays += calcItemStats(summary.activeItems[i], today).days;
    }
    list.push(`在役 ${summary.activeItems.length} 件好物已累计陪伴 ${totalDays} 天，每件都没白买`);
  }

  if (summary.activeSubs.length > 0) {
    list.push(`当前 ${summary.activeSubs.length} 项固定订阅，折合每天 ¥${formatMoney(summary.subDaily)}，花销心里有数`);
  }

  if (summary.reminders.length === 0) {
    list.push('未来 14 天没有待处理到期项，今天可以安心过日子');
  }

  if (list.length === 0) {
    list.push('拾起生活里值得留下的物，今天也要轻装前行');
  }
  return list;
}

const POSTER_BAR_COLORS: string[] = ['#C56231', '#E3A06A', '#3D8B62', '#7D67BA'];

export function buildArchivePosterData(data: AppData, today: string = todayStr()): ArchivePosterData {
  const activeItems = data.items.filter((i: ItemRecord) => i.status === 'active');
  const retiredItems = data.items.filter((i: ItemRecord) => i.status === 'retired');

  let totalCompanionDays = 0;
  let longestItem: ItemRecord | null = null;
  let longestDays = 0;
  let cheapestItem: ItemRecord | null = null;
  let cheapestDaily = Number.MAX_VALUE;
  const catTotals = new Map<string, number>();
  let totalPrice = 0;

  for (let i = 0; i < activeItems.length; i++) {
    const it = activeItems[i];
    const st = calcItemStats(it, today);
    totalCompanionDays += st.days;
    if (st.days > longestDays) {
      longestDays = st.days;
      longestItem = it;
    }
    if (st.hasPrice && st.daily < cheapestDaily) {
      cheapestDaily = st.daily;
      cheapestItem = it;
    }
    if (it.price > 0) {
      totalPrice += it.price;
      const prev = catTotals.get(it.cat) ?? 0;
      catTotals.set(it.cat, prev + it.price);
    }
  }

  const categoryShares: PosterCategoryShare[] = [];
  if (totalPrice > 0) {
    const entries: Array<[string, number]> = [];
    catTotals.forEach((amount: number, cat: string) => {
      entries.push([cat, amount]);
    });
    entries.sort((a: [string, number], b: [string, number]) => b[1] - a[1]);

    const top = entries.slice(0, 3);
    let restAmount = 0;
    for (let i = 3; i < entries.length; i++) {
      restAmount += entries[i][1];
    }
    if (restAmount > 0) {
      top.push(['其他', restAmount]);
    }

    let usedPct = 0;
    for (let i = 0; i < top.length; i++) {
      const isLast = i === top.length - 1;
      const pct = isLast
        ? Math.max(1, 100 - usedPct)
        : Math.max(1, Math.round((top[i][1] / totalPrice) * 100));
      usedPct += pct;
      categoryShares.push({
        cat: top[i][0],
        amount: top[i][1],
        percent: pct,
        color: POSTER_BAR_COLORS[i % POSTER_BAR_COLORS.length]
      });
    }
  }

  let retiredResaleTotal = 0;
  for (let i = 0; i < retiredItems.length; i++) {
    if (retiredItems[i].resale > 0) {
      retiredResaleTotal += retiredItems[i].resale;
    }
  }

  const monthLabel = today.length >= 7 ? today.slice(0, 7).replace('-', '.') : today;
  return {
    monthLabel,
    totalCompanionDays,
    longestItem,
    longestDays,
    cheapestItem,
    cheapestDaily: cheapestItem ? cheapestDaily : 0,
    categoryShares,
    retiredCount: retiredItems.length,
    retiredResaleTotal
  };
}

export function createEmptyData(privacyAccepted: boolean = true, themeMode: ThemeMode = 'system'): AppData {
  return {
    version: 1,
    privacyAccepted,
    themeMode,
    items: [],
    subs: [],
    fresh: []
  };
}

export function createDemoData(privacyAccepted: boolean = true, themeMode: ThemeMode = 'system'): AppData {
  const today = todayStr();
  return {
    version: 1,
    privacyAccepted,
    themeMode,
    items: [
      {
        id: 1, name: '米白羊毛大衣', cat: '衣物', season: '秋冬', location: '主卧衣柜',
        icon: 'coat', photoPath: '', price: 1299, buyDate: addDaysToStr(today, -410),
        status: 'active', retireDate: '', resale: 0, retireReason: ''
      },
      {
        id: 2, name: '纯棉白T恤', cat: '衣物', season: '春夏', location: '主卧衣柜',
        icon: 'shirt', photoPath: '', price: 129, buyDate: addDaysToStr(today, -185),
        status: 'active', retireDate: '', resale: 0, retireReason: ''
      },
      {
        id: 3, name: '复古慢跑鞋', cat: '衣物', season: '四季', location: '玄关鞋柜',
        icon: 'shoe', photoPath: '', price: 699, buyDate: addDaysToStr(today, -260),
        status: 'active', retireDate: '', resale: 0, retireReason: ''
      },
      {
        id: 4, name: '羊绒围巾（礼物）', cat: '衣物', season: '冬季', location: '衣柜抽屉',
        icon: 'bag', photoPath: '', price: 0, buyDate: addDaysToStr(today, -310),
        status: 'active', retireDate: '', resale: 0, retireReason: ''
      },
      {
        id: 5, name: '华为 Mate 70 Pro', cat: '数码', season: '', location: '随身',
        icon: 'phone', photoPath: '', price: 6999, buyDate: addDaysToStr(today, -195),
        status: 'active', retireDate: '', resale: 0, retireReason: ''
      },
      {
        id: 6, name: '降噪头戴耳机', cat: '数码', season: '', location: '书桌',
        icon: 'headphones', photoPath: '', price: 1899, buyDate: addDaysToStr(today, -420),
        status: 'active', retireDate: '', resale: 0, retireReason: ''
      },
      {
        id: 7, name: '旧款帆布双肩包', cat: '衣物', season: '', location: '',
        icon: 'bag', photoPath: '', price: 320, buyDate: addDaysToStr(today, -780),
        status: 'retired', retireDate: addDaysToStr(today, -60), resale: 0, retireReason: '用坏了'
      }
    ],
    subs: [
      {
        id: 11, name: '华为云空间 200GB', cat: '云盘', icon: 'cloud',
        price: 21, cycle: 'month', customDays: 30, nextDate: addDaysToStr(today, 3), status: 'active'
      },
      {
        id: 12, name: '哔哩哔哩大会员', cat: '影音', icon: 'tv',
        price: 148, cycle: 'year', customDays: 365, nextDate: addDaysToStr(today, 42), status: 'active'
      },
      {
        id: 13, name: 'AI 效率助手 Pro', cat: 'AI', icon: 'spark',
        price: 68, cycle: 'month', customDays: 30, nextDate: today, status: 'active'
      }
    ],
    fresh: [
      {
        id: 21, name: '鲜牛奶 950ml', cat: '食品', location: '冰箱', icon: 'milk',
        expireDate: addDaysToStr(today, 2), qty: 2, initQty: 3, unit: '盒', status: 'active',
        logs: [{ text: '拿走 1 盒', time: '昨日 08:20' }]
      },
      {
        id: 22, name: '防晒乳 SPF50', cat: '美妆', location: '浴室镜柜', icon: 'bottle',
        expireDate: addDaysToStr(today, -1), qty: 1, initQty: 1, unit: '瓶', status: 'active',
        logs: []
      },
      {
        id: 23, name: '挂耳咖啡豆', cat: '食品', location: '客厅 · 橱柜', icon: 'leaf',
        expireDate: addDaysToStr(today, 45), qty: 12, initQty: 18, unit: '包', status: 'active',
        logs: []
      }
    ]
  };
}
