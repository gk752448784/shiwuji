import {
  calcFreshBucket,
  calcItemStats,
  calcSubStats,
  cycleLabel,
  formatIntMoney,
  formatMoney,
  FreshRecord,
  getIconResource,
  ItemRecord,
  SubRecord
} from '../model/Models';
import { ThemeTokens } from '../theme/Theme';
import { isCutoutPhoto } from '../utils/MediaHelper';

export function tagBg(t: ThemeTokens, level: string): string {
  if (level === 'danger') {
    return t.dangerSoft;
  }
  if (level === 'warn') {
    return t.warnSoft;
  }
  return t.freshSoft;
}

export function tagInk(t: ThemeTokens, level: string): string {
  if (level === 'danger') {
    return t.dangerInk;
  }
  if (level === 'warn') {
    return t.warnInk;
  }
  return t.freshInk;
}

export function stageGradientColors(isDark: boolean): Array<[ResourceColor, number]> {
  if (isDark) {
    return [['#2B2723', 0.0], ['#24201C', 1.0]];
  }
  return [['#F7F3EC', 0.0], ['#EFE9DF', 1.0]];
}

export function getSubCountdownText(s: SubRecord): string {
  if (s.status === 'stopped') {
    return '已停订';
  }
  const left = calcSubStats(s).left;
  if (left < 0) {
    return `逾期 ${Math.abs(left)}天`;
  }
  if (left === 0) {
    return '今日扣费';
  }
  return `${left}天后`;
}

export function getSubCountdownLevel(s: SubRecord): 'danger' | 'warn' | 'sub' | 'muted' {
  if (s.status === 'stopped') {
    return 'muted';
  }
  const left = calcSubStats(s).left;
  if (left <= 0) {
    return 'danger';
  }
  if (left <= 7) {
    return 'warn';
  }
  return 'sub';
}

@Component
export struct ItemRowCard {
  @Prop t: ThemeTokens;
  @Prop item: ItemRecord;
  onEdit: (it: ItemRecord) => void = () => {};

  build() {
    Row({ space: 12 }) {
      if (this.item.photoPath.length > 0) {
        Image(this.item.photoPath)
          .width(48)
          .height(48)
          .borderRadius(12)
          .objectFit(ImageFit.Cover)
      } else {
        Column() {
          Image(getIconResource(this.item.icon))
            .width(22)
            .height(22)
        }
        .width(48)
        .height(48)
        .borderRadius(12)
        .backgroundColor(this.item.cat === '衣物' ? this.t.clothSoft : this.t.brandSoft)
        .justifyContent(FlexAlign.Center)
      }

      Column({ space: 4 }) {
        Text(this.item.name)
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.t.text1)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Row({ space: 6 }) {
          if (this.item.location.length > 0) {
            Text(this.item.location)
              .fontSize(11)
              .fontColor(this.t.text2)
              .backgroundColor(this.t.subtle)
              .padding({ left: 6, right: 6, top: 2, bottom: 2 })
              .borderRadius(6)
          }
          Text(`${this.item.season.length > 0 ? this.item.season + ' · ' : ''}陪伴 ${calcItemStats(this.item).days} 天`)
            .fontSize(12)
            .fontColor(this.t.text2)
        }
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)

      Column({ space: 2 }) {
        if (this.item.status === 'retired') {
          if (calcItemStats(this.item).hasPrice) {
            Text(`¥${formatMoney(calcItemStats(this.item).daily)}/天`)
              .fontSize(14)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.t.brandInk)
            Text(`净折 ¥${formatIntMoney(calcItemStats(this.item).net)} · ${this.item.retireReason.length > 0 ? this.item.retireReason : '已断舍离'}`)
              .fontSize(10.5)
              .fontColor(this.t.text3)
          } else {
            Text(this.item.retireReason.length > 0 ? this.item.retireReason : '已断舍离')
              .fontSize(11)
              .fontColor(this.t.text2)
              .backgroundColor(this.t.subtle)
              .padding({ left: 6, right: 6, top: 2, bottom: 2 })
              .borderRadius(6)
            if (this.item.retireDate.length > 0) {
              Text(this.item.retireDate)
                .fontSize(10.5)
                .fontColor(this.t.text3)
            }
          }
        } else if (calcItemStats(this.item).hasPrice) {
          Text(`¥${formatMoney(calcItemStats(this.item).daily)}/天`)
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.t.text1)
          Text(`¥${formatIntMoney(this.item.price)}`)
            .fontSize(11)
            .fontColor(this.t.text3)
        } else {
          Text('未记价格')
            .fontSize(12)
            .fontColor(this.t.text3)
          Text(this.item.buyDate)
            .fontSize(11)
            .fontColor(this.t.text3)
        }
      }
      .alignItems(HorizontalAlign.End)
    }
    .width('100%')
    .padding(12)
    .backgroundColor(this.t.surface)
    .border({ width: 1, color: this.t.hairline, radius: 16 })
    .borderRadius(16)
    .onClick(() => {
      this.onEdit(this.item);
    })
  }
}

@Component
export struct SubRowCard {
  @Prop t: ThemeTokens;
  @Prop sub: SubRecord;
  onEdit: (s: SubRecord) => void = () => {};

  build() {
    Row({ space: 12 }) {
      Column() {
        Image(getIconResource(this.sub.icon))
          .width(22)
          .height(22)
      }
      .width(44)
      .height(44)
      .borderRadius(12)
      .backgroundColor(this.t.subSoft)
      .justifyContent(FlexAlign.Center)

      Column({ space: 4 }) {
        Text(this.sub.name)
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.t.text1)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Text(`${cycleLabel(this.sub.cycle, this.sub.customDays)} ¥${this.sub.price} · ${this.sub.nextDate}`)
          .fontSize(12)
          .fontColor(this.t.text2)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)

      Column({ space: 4 }) {
        Text(getSubCountdownText(this.sub))
          .fontSize(10.5)
          .fontWeight(FontWeight.Medium)
          .fontColor(
            getSubCountdownLevel(this.sub) === 'danger' ? this.t.dangerInk :
              (getSubCountdownLevel(this.sub) === 'warn' ? this.t.warnInk :
                (getSubCountdownLevel(this.sub) === 'muted' ? this.t.text3 : this.t.subInk))
          )
          .backgroundColor(
            getSubCountdownLevel(this.sub) === 'danger' ? this.t.dangerSoft :
              (getSubCountdownLevel(this.sub) === 'warn' ? this.t.warnSoft :
                (getSubCountdownLevel(this.sub) === 'muted' ? this.t.subtle : this.t.subSoft))
          )
          .padding({ left: 7, right: 7, top: 2, bottom: 2 })
          .borderRadius(6)

        Text(`¥${formatMoney(calcSubStats(this.sub).daily)}/天`)
          .fontSize(13)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.t.text1)
      }
      .alignItems(HorizontalAlign.End)
    }
    .width('100%')
    .padding(12)
    .backgroundColor(this.t.surface)
    .border({ width: 1, color: this.t.hairline, radius: 16 })
    .borderRadius(16)
    .opacity(this.sub.status === 'stopped' ? 0.62 : 1)
    .onClick(() => {
      this.onEdit(this.sub);
    })
  }
}

@Component
export struct FreshRowCard {
  @Prop t: ThemeTokens;
  @Prop fresh: FreshRecord;
  onEdit: (f: FreshRecord) => void = () => {};
  onConsume: (id: number, delta: number) => void = () => {};

  build() {
    Row({ space: 12 }) {
      Column() {
        Image(getIconResource(this.fresh.icon))
          .width(22)
          .height(22)
      }
      .width(44)
      .height(44)
      .borderRadius(12)
      .backgroundColor(this.t.freshSoft)
      .justifyContent(FlexAlign.Center)

      Column({ space: 4 }) {
        Text(this.fresh.name)
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.t.text1)
          .maxLines(1)
        Row({ space: 6 }) {
          if (this.fresh.location.length > 0) {
            Text(this.fresh.location)
              .fontSize(11)
              .fontColor(this.t.text2)
              .backgroundColor(this.t.subtle)
              .padding({ left: 6, right: 6, top: 2, bottom: 2 })
              .borderRadius(6)
          }
          Text(this.fresh.status === 'done'
            ? `${this.fresh.cat} · ${this.fresh.expireDate.slice(5)}`
            : `${this.fresh.expireDate.slice(5)}到期 · 剩 ${this.fresh.qty}${this.fresh.unit}`)
            .fontSize(12)
            .fontColor(this.t.text2)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)

      Column({ space: 6 }) {
        if (this.fresh.status === 'done') {
          Text('已用完')
            .fontSize(11)
            .fontColor(this.t.text3)
            .backgroundColor(this.t.subtle)
            .padding({ left: 8, right: 8, top: 3, bottom: 3 })
            .borderRadius(6)
        } else {
          Text(calcFreshBucket(this.fresh).label)
            .fontSize(11)
            .fontWeight(FontWeight.Medium)
            .fontColor(tagInk(this.t, calcFreshBucket(this.fresh).left < 0 ? 'danger' : (calcFreshBucket(this.fresh).left <= 7 ? 'warn' : 'fresh')))
            .backgroundColor(tagBg(this.t, calcFreshBucket(this.fresh).left < 0 ? 'danger' : (calcFreshBucket(this.fresh).left <= 7 ? 'warn' : 'fresh')))
            .padding({ left: 8, right: 8, top: 3, bottom: 3 })
            .borderRadius(6)

          Row({ space: 6 }) {
            Text(this.fresh.qty <= 1 ? '用完' : '−1')
              .fontSize(12)
              .fontColor(this.t.text1)
              .backgroundColor(this.t.subtle)
              .border({ width: 1, color: this.t.hairline, radius: 8 })
              .borderRadius(8)
              .padding({ left: 8, right: 8, top: 4, bottom: 4 })
              .onClick(() => {
                this.onConsume(this.fresh.id, -1);
              })
            Text('+1')
              .fontSize(12)
              .fontColor(this.t.text1)
              .backgroundColor(this.t.subtle)
              .border({ width: 1, color: this.t.hairline, radius: 8 })
              .borderRadius(8)
              .padding({ left: 8, right: 8, top: 4, bottom: 4 })
              .onClick(() => {
                this.onConsume(this.fresh.id, 1);
              })
          }
        }
      }
      .alignItems(HorizontalAlign.End)
    }
    .width('100%')
    .padding(12)
    .backgroundColor(this.t.surface)
    .border({ width: 1, color: this.t.hairline, radius: 16 })
    .borderRadius(16)
    .opacity(this.fresh.status === 'done' ? 0.68 : 1)
    .onClick(() => {
      this.onEdit(this.fresh);
    })
  }
}

@Component
export struct ShowcaseCard {
  @Prop t: ThemeTokens;
  @Prop item: ItemRecord;
  onEdit: (it: ItemRecord) => void = () => {};
  onRetire: (id: number) => void = () => {};
  onReactivate: (id: number) => void = () => {};
  onDelete: (id: number) => void = () => {};

  @Builder
  private buildContextMenu() {
    Column({ space: 2 }) {
      if (this.item.status === 'active') {
        Row() {
          Text('送别（断舍离）')
            .fontSize(13.5)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.t.text1)
        }
        .width('100%')
        .padding({ left: 14, right: 14, top: 10, bottom: 10 })
        .borderRadius(10)
        .onClick(() => { this.onRetire(this.item.id); })
      } else {
        Row() {
          Text('恢复为在役')
            .fontSize(13.5)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.t.brandInk)
        }
        .width('100%')
        .padding({ left: 14, right: 14, top: 10, bottom: 10 })
        .borderRadius(10)
        .onClick(() => { this.onReactivate(this.item.id); })
      }

      Column()
        .width('100%')
        .height(1)
        .backgroundColor(this.t.subtle)
        .margin({ top: 2, bottom: 2 })

      Row() {
        Text('删除记录')
          .fontSize(13.5)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.t.dangerInk)
      }
      .width('100%')
      .padding({ left: 14, right: 14, top: 10, bottom: 10 })
      .borderRadius(10)
      .onClick(() => { this.onDelete(this.item.id); })
    }
    .width(156)
    .padding(6)
    .backgroundColor(this.t.surface)
    .border({ width: 1, color: this.t.hairline, radius: 16 })
    .borderRadius(16)
  }

  build() {
    Column() {
      Stack({ alignContent: Alignment.TopEnd }) {
        Column() {
          if (this.item.photoPath.length > 0) {
            Image(this.item.photoPath)
              .width('100%')
              .height('100%')
              .padding(isCutoutPhoto(this.item.photoPath) ? 4 : 0)
              .objectFit(isCutoutPhoto(this.item.photoPath) ? ImageFit.Contain : ImageFit.Cover)
          } else {
            Column() {
              Image(getIconResource(this.item.icon))
                .width(26)
                .height(26)
            }
            .width(48)
            .height(48)
            .borderRadius(15)
            .backgroundColor(this.t.isDark ? '#CC2B2824' : '#DBFFFFFF')
            .shadow({
              radius: 10,
              color: this.t.isDark ? '#33000000' : '#142D4B73',
              offsetY: 4
            })
            .justifyContent(FlexAlign.Center)
          }
        }
        .width('100%')
        .height(86)
        .borderRadius(12)
        .linearGradient({
          angle: 155,
          colors: stageGradientColors(this.t.isDark)
        })
        .clip(true)
        .justifyContent(FlexAlign.Center)

        Text(`${calcItemStats(this.item).days}天`)
          .fontSize(9.5)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.t.freshInk)
          .backgroundColor(this.t.isDark ? '#D9211F1C' : '#E6FFFFFF')
          .borderRadius(99)
          .padding({ left: 6, right: 6, top: 2, bottom: 2 })
          .margin({ top: 5, right: 5 })
      }
      .width('100%')
      .padding({ left: 5, right: 5, top: 5 })

      Column({ space: 2 }) {
        Text(this.item.name)
          .fontSize(12)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.t.text1)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Text(calcItemStats(this.item).hasPrice ? `¥${formatMoney(calcItemStats(this.item).daily)}/天` : '未记价格')
          .fontSize(10.5)
          .fontWeight(FontWeight.Medium)
          .fontColor(calcItemStats(this.item).hasPrice ? this.t.brand : this.t.text3)
          .maxLines(1)
      }
      .width('100%')
      .padding({ left: 8, right: 8, top: 7, bottom: 9 })
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .backgroundColor(this.t.surface)
    .border({ width: this.t.isDark ? 1 : 0, color: this.t.hairline, radius: 16 })
    .borderRadius(16)
    .shadow({
      radius: 14,
      color: this.t.isDark ? '#28000000' : '#10231F1B',
      offsetY: 4
    })
    .clip(true)
    .onClick(() => {
      this.onEdit(this.item);
    })
    .bindContextMenu(this.buildContextMenu(), ResponseType.LongPress)
  }
}

@Component
export struct SearchResultsView {
  @Prop t: ThemeTokens;
  @Prop query: string;
  @Prop items: ItemRecord[];
  @Prop subs: SubRecord[];
  @Prop fresh: FreshRecord[];
  @Prop dataRev: number;
  onEditItem: (it: ItemRecord) => void = () => {};
  onEditSub: (s: SubRecord) => void = () => {};
  onEditFresh: (f: FreshRecord) => void = () => {};
  onConsumeFresh: (id: number, delta: number) => void = () => {};

  private matchedItems(): ItemRecord[] {
    const q = this.query.trim().toLowerCase();
    return this.items.filter((i: ItemRecord) =>
      i.name.toLowerCase().includes(q) || i.cat.toLowerCase().includes(q) || i.location.toLowerCase().includes(q)
    );
  }

  private matchedSubs(): SubRecord[] {
    const q = this.query.trim().toLowerCase();
    return this.subs.filter((s: SubRecord) =>
      s.name.toLowerCase().includes(q) || s.cat.toLowerCase().includes(q)
    );
  }

  private matchedFresh(): FreshRecord[] {
    const q = this.query.trim().toLowerCase();
    return this.fresh.filter((f: FreshRecord) =>
      f.name.toLowerCase().includes(q) || f.cat.toLowerCase().includes(q) || f.location.toLowerCase().includes(q)
    );
  }

  build() {
    Column({ space: 8 }) {
      Text(`搜索「${this.query.trim()}」`)
        .fontSize(14)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.t.text2)
        .width('100%')

      ForEach(this.matchedItems(), (it: ItemRecord) => {
        ItemRowCard({ t: this.t, item: it, onEdit: this.onEditItem })
      }, (it: ItemRecord) => `si_${it.id}_${this.dataRev}`)

      ForEach(this.matchedSubs(), (s: SubRecord) => {
        SubRowCard({ t: this.t, sub: s, onEdit: this.onEditSub })
      }, (s: SubRecord) => `ss_${s.id}_${this.dataRev}`)

      ForEach(this.matchedFresh(), (f: FreshRecord) => {
        FreshRowCard({ t: this.t, fresh: f, onEdit: this.onEditFresh, onConsume: this.onConsumeFresh })
      }, (f: FreshRecord) => `sf_${f.id}_${this.dataRev}`)

      if (this.matchedItems().length === 0 && this.matchedSubs().length === 0 && this.matchedFresh().length === 0) {
        Column() {
          Text(`未找到「${this.query.trim()}」相关记录`)
            .fontSize(13)
            .fontColor(this.t.text2)
        }
        .width('100%')
        .padding(24)
        .backgroundColor(this.t.surface)
        .borderRadius(16)
        .border({ width: 1, color: this.t.hairlineStrong, style: BorderStyle.Dashed, radius: 16 })
      }
    }
    .width('100%')
  }
}
