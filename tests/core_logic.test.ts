import { describe, it } from 'node:test';
import assert from 'node:assert/strict';
import {
  addBillingMonths,
  addDaysToStr,
  autoMatchIcon,
  buildArchivePosterData,
  buildCompanionWhispers,
  buildWidgetPayload,
  calcFreshBucket,
  calcItemStats,
  calcRetirePreviewSummary,
  calcSubRenewal,
  calcSubStats,
  canAdvanceSubscriptionDays,
  computeSummary,
  createEmptyData,
  ICON_GROUPS,
  isValidDateStr,
  reorderBySubset
} from '../entry/src/main/ets/model/CoreLogic.ts';
import type { FreshRecord, ItemRecord, SubRecord } from '../entry/src/main/ets/model/CoreLogic.ts';

function makeItem(overrides: Partial<ItemRecord> = {}): ItemRecord {
  return {
    id: 1, name: '羊毛大衣', cat: '衣物', season: '秋冬', location: '衣柜',
    icon: 'coat', photoPath: '', price: 1000, buyDate: '2026-01-01',
    status: 'active', retireDate: '', resale: 0, retireReason: '',
    ...overrides
  };
}

function makeSub(overrides: Partial<SubRecord> = {}): SubRecord {
  return {
    id: 10, name: '云空间', cat: '云盘', icon: 'cloud',
    price: 30, cycle: 'month', customDays: 30, nextDate: '2026-01-31',
    status: 'active',
    ...overrides
  };
}

function makeFresh(overrides: Partial<FreshRecord> = {}): FreshRecord {
  return {
    id: 20, name: '鲜牛奶', cat: '食品', location: '冰箱', icon: 'milk',
    expireDate: '2026-05-10', qty: 2, initQty: 2, unit: '盒',
    status: 'active', logs: [],
    ...overrides
  };
}

describe('Date & validation helpers', () => {
  it('validates real calendar dates and rejects invalid ones', () => {
    assert.equal(isValidDateStr('2026-02-28'), true);
    assert.equal(isValidDateStr('2024-02-29'), true);
    assert.equal(isValidDateStr('2026-02-29'), false);
    assert.equal(isValidDateStr('2026-02-30'), false);
    assert.equal(isValidDateStr('2026-13-01'), false);
    assert.equal(isValidDateStr('not-a-date'), false);
  });

  it('guards custom subscription day overflow', () => {
    assert.equal(canAdvanceSubscriptionDays('2026-01-01', 30), true);
    assert.equal(canAdvanceSubscriptionDays('2026-01-01', 0), false);
    assert.equal(canAdvanceSubscriptionDays('2026-01-01', -5), false);
    assert.equal(canAdvanceSubscriptionDays('9999-12-30', 5), false);
  });
});

describe('Item stats & retire depreciation', () => {
  it('calculates active item days and daily cost inclusive of purchase day', () => {
    const st = calcItemStats(makeItem({ price: 1000, buyDate: '2026-01-01' }), '2026-01-10');
    assert.equal(st.days, 10);
    assert.equal(st.hasPrice, true);
    assert.equal(st.net, 1000);
    assert.equal(st.daily, 100);
  });

  it('handles unpriced items cleanly', () => {
    const st = calcItemStats(makeItem({ price: 0, buyDate: '2026-01-01' }), '2026-01-05');
    assert.equal(st.hasPrice, false);
    assert.equal(st.daily, 0);
  });

  it('calculates retired item net depreciation with resale and custom retire date', () => {
    const it = makeItem({
      price: 1000, buyDate: '2026-01-01', status: 'retired',
      retireDate: '2026-01-20', resale: 400, retireReason: '出闲置'
    });
    const st = calcItemStats(it, '2026-12-31');
    assert.equal(st.days, 20);
    assert.equal(st.net, 600);
    assert.equal(st.daily, 30);
    const preview = calcRetirePreviewSummary('2026-01-01', '1000', '2026-01-20', '出闲置', '400');
    assert.equal(preview, '陪伴 20 天 · 净折 ¥600 · ¥30.00/天');
  });
});

describe('Calendar-based subscription renewal', () => {
  it('preserves 31st anchor across short February: 1/31 -> 2/28 -> 3/31', () => {
    const sub1 = makeSub({ cycle: 'month', nextDate: '2026-01-31' });
    const r1 = calcSubRenewal(sub1, '2026-01-31');
    assert.deepEqual(r1, { nextDate: '2026-02-28', billingDay: 31 });

    const sub2 = makeSub({ cycle: 'month', nextDate: r1!.nextDate, billingDay: r1!.billingDay });
    const r2 = calcSubRenewal(sub2, '2026-02-28');
    assert.deepEqual(r2, { nextDate: '2026-03-31', billingDay: 31 });
  });

  it('preserves 30th anchor across February: 1/30 -> 2/28 -> 3/30', () => {
    const sub1 = makeSub({ cycle: 'month', nextDate: '2026-01-30' });
    const r1 = calcSubRenewal(sub1, '2026-01-30');
    assert.deepEqual(r1, { nextDate: '2026-02-28', billingDay: 30 });

    const sub2 = makeSub({ cycle: 'month', nextDate: r1!.nextDate, billingDay: r1!.billingDay });
    const r2 = calcSubRenewal(sub2, '2026-02-28');
    assert.deepEqual(r2, { nextDate: '2026-03-30', billingDay: 30 });
  });

  it('handles leap year Feb 29 -> 2025 Feb 28 -> 2028 Feb 29 for yearly sub', () => {
    assert.equal(addBillingMonths('2024-02-29', 12, 29), '2025-02-28');
    assert.equal(addBillingMonths('2024-02-29', 48, 29), '2028-02-29');
  });

  it('fast-forwards overdue monthly sub to next future billing date preserving anchor', () => {
    const sub = makeSub({ cycle: 'month', nextDate: '2026-01-31' });
    const r = calcSubRenewal(sub, '2026-04-05');
    assert.deepEqual(r, { nextDate: '2026-04-30', billingDay: 31 });
  });

  it('advances week and custom cycles by exact days', () => {
    const w = calcSubRenewal(makeSub({ cycle: 'week', nextDate: '2026-05-01' }), '2026-05-01');
    assert.deepEqual(w, { nextDate: '2026-05-08' });
    const c = calcSubRenewal(makeSub({ cycle: 'custom', customDays: 45, nextDate: '2026-05-01' }), '2026-05-01');
    assert.deepEqual(c, { nextDate: addDaysToStr('2026-05-01', 45) });
  });

  it('computes monthly & daily subscription cost accurately', () => {
    const st = calcSubStats(makeSub({ price: 360, cycle: 'year', nextDate: '2026-06-01' }), '2026-05-20');
    assert.equal(st.monthly, 30);
    assert.equal(st.daily, 1);
    assert.equal(st.left, 12);
  });
});

describe('Fresh buckets, summary & widget payload', () => {
  it('classifies expired, today, soon (<=7d), and fresh (>7d)', () => {
    assert.equal(calcFreshBucket(makeFresh({ expireDate: '2026-05-08' }), '2026-05-10').bucket, 'expired');
    assert.equal(calcFreshBucket(makeFresh({ expireDate: '2026-05-10' }), '2026-05-10').label, '今日到期');
    assert.equal(calcFreshBucket(makeFresh({ expireDate: '2026-05-15' }), '2026-05-10').bucket, 'soon');
    assert.equal(calcFreshBucket(makeFresh({ expireDate: '2026-05-25' }), '2026-05-10').bucket, 'fresh');
  });

  it('excludes done fresh and retired items from active summary & builds widget deep-link payload', () => {
    const data = createEmptyData(true, 'light');
    data.items = [
      makeItem({ id: 1, price: 100, buyDate: '2026-05-01', status: 'active' }),
      makeItem({ id: 2, price: 999, buyDate: '2026-05-01', status: 'retired', retireDate: '2026-05-05' })
    ];
    data.subs = [
      makeSub({ id: 10, price: 30, cycle: 'month', nextDate: '2026-05-12', status: 'active' }),
      makeSub({ id: 11, price: 99, cycle: 'month', nextDate: '2026-05-11', status: 'stopped' })
    ];
    data.fresh = [
      makeFresh({ id: 20, expireDate: '2026-05-09', qty: 1, status: 'active' }),
      makeFresh({ id: 21, expireDate: '2026-05-09', qty: 0, status: 'done' })
    ];

    const sum = computeSummary(data, '2026-05-10');
    assert.equal(sum.activeItems.length, 1);
    assert.equal(sum.activeSubs.length, 1);
    assert.equal(sum.activeFresh.length, 1);
    assert.equal(sum.reminders.length, 2);
    assert.equal(sum.reminders[0].kind, 'fresh');
    assert.equal(sum.reminders[0].id, 20);

    const payload = buildWidgetPayload(data, true, '2026-05-10');
    assert.equal(payload.topAlertKind, 'fresh');
    assert.equal(payload.topAlertId, 20);
    assert.equal(payload.rows.length, 2);

    const whispers = buildCompanionWhispers(sum, '2026-05-10');
    assert.ok(whispers.length >= 2);
  });
});

describe('Subset drag-to-reorder & 62-icon library', () => {
  it('reorders filtered items in-place without disturbing unfiltered slots', () => {
    const full = [
      makeItem({ id: 1, cat: '数码' }),
      makeItem({ id: 2, cat: '衣物' }),
      makeItem({ id: 3, cat: '数码' }),
      makeItem({ id: 4, cat: '家居' }),
      makeItem({ id: 5, cat: '数码' })
    ];
    const filtered = full.filter((x) => x.cat === '数码'); // [1, 3, 5]
    const next = reorderBySubset(full, filtered, 2, 0);
    assert.ok(next !== null);
    assert.deepEqual(next!.map((x) => x.id), [5, 2, 1, 4, 3]);
  });

  it('has 62 icons across 6 groups and matches common keywords', () => {
    const total = ICON_GROUPS.reduce((acc, g) => acc + g.icons.length, 0);
    assert.equal(total, 62);
    assert.deepEqual(autoMatchIcon('华为手表GT6'), { icon: 'watch', cat: '数码' });
    assert.deepEqual(autoMatchIcon('车险保单'), { icon: 'shield', cat: '保险' });
    assert.deepEqual(autoMatchIcon('防晒霜'), { icon: 'bottle', cat: '美妆' });
  });

  it('aggregates archive poster stats, top 3 + other category shares, and retired resale', () => {
    const data = createEmptyData(true, 'light');
    data.items = [
      makeItem({ id: 1, name: 'NAS', cat: '数码', price: 2000, buyDate: '2025-01-01' }),
      makeItem({ id: 2, name: '耳机', cat: '数码', price: 1000, buyDate: '2025-06-01' }),
      makeItem({ id: 3, name: '大衣', cat: '衣物', price: 1000, buyDate: '2026-01-01' }),
      makeItem({ id: 4, name: '扫地机', cat: '家电', price: 500, buyDate: '2026-03-01' }),
      makeItem({ id: 5, name: '头盔', cat: '出行', price: 300, buyDate: '2026-04-01' }),
      makeItem({ id: 6, name: '旧包', cat: '衣物', price: 500, buyDate: '2024-01-01', status: 'retired', retireDate: '2025-01-01', resale: 260, retireReason: '出闲置' })
    ];
    const poster = buildArchivePosterData(data, '2026-05-01');
    assert.equal(poster.monthLabel, '2026.05');
    assert.equal(poster.longestItem?.id, 1);
    assert.equal(poster.cheapestItem?.id, 2);
    assert.equal(poster.categoryShares.length, 4);
    assert.equal(poster.categoryShares[0].cat, '数码');
    assert.equal(poster.categoryShares[3].cat, '其他');
    assert.equal(poster.categoryShares.reduce((s, c) => s + c.percent, 0), 100);
    assert.equal(poster.retiredCount, 1);
    assert.equal(poster.retiredResaleTotal, 260);
  });
});
