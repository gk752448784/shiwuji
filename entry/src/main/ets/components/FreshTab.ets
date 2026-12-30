import { calcFreshBucket, FreshRecord, SummaryData } from '../model/Models';
import { ThemeTokens } from '../theme/Theme';
import { FreshRowCard } from './Cards';

export type FreshFilterKind = 'all' | 'expired' | 'soon' | 'fresh' | 'done';

@Component
export struct FreshTab {
  @Prop t: ThemeTokens;
  @Prop fresh: FreshRecord[];
  @Prop summary: SummaryData;
  @Prop freshFilter: FreshFilterKind;
  @Prop dataRev: number;

  onFilterChange: (f: FreshFilterKind) => void = () => {};
  onOpenAdd: () => void = () => {};
  onEditFresh: (f: FreshRecord) => void = () => {};
  onConsumeFresh: (id: number, delta: number) => void = () => {};
  onConsumeAll: (id: number) => void = () => {};
  onRestoreFresh: (id: number) => void = () => {};
  onDeleteFresh: (id: number) => void = () => {};
  onReorder: (from: number, to: number) => void = () => {};

  private bucketCount(kind: FreshFilterKind): number {
    if (kind === 'done') {
      return this.fresh.filter((f: FreshRecord) => f.status === 'done').length;
    }
    if (kind === 'all') {
      return this.summary.activeFresh.length;
    }
    let cnt = 0;
    for (let i = 0; i < this.summary.activeFresh.length; i++) {
      if (calcFreshBucket(this.summary.activeFresh[i]).bucket === kind) {
        cnt++;
      }
    }
    return cnt;
  }

  private filtered(): FreshRecord[] {
    if (this.freshFilter === 'done') {
      return this.fresh.filter((f: FreshRecord) => f.status === 'done');
    }
    return this.fresh.filter((f: FreshRecord) => {
      if (f.status !== 'active') {
        return false;
      }
      if (this.freshFilter === 'all') {
        return true;
      }
      return calcFreshBucket(f).bucket === this.freshFilter;
    });
  }

  @Builder
  private buildSwipeActions(f: FreshRecord) {
    Row({ space: 6 }) {
      if (f.status === 'active') {
        if (f.qty > 1) {
          Column() {
            Text('全用完')
              .fontSize(12)
              .fontWeight(FontWeight.Medium)
              .fontColor('#FFFFFF')
          }
          .width(58)
          .height('100%')
          .backgroundColor('#2A7B4F')
          .borderRadius(14)
          .justifyContent(FlexAlign.Center)
          .onClick(() => { this.onConsumeAll(f.id); })
        }
      } else {
        Column() {
          Text('恢复')
            .fontSize(12)
            .fontWeight(FontWeight.Medium)
            .fontColor('#FFFFFF')
        }
        .width(56)
        .height('100%')
        .backgroundColor(this.t.brand)
        .borderRadius(14)
        .justifyContent(FlexAlign.Center)
        .onClick(() => { this.onRestoreFresh(f.id); })
      }

      Column() {
        Text('删除')
          .fontSize(12)
          .fontWeight(FontWeight.Medium)
          .fontColor('#FFFFFF')
      }
      .width(56)
      .height('100%')
      .backgroundColor('#C94638')
      .borderRadius(14)
      .justifyContent(FlexAlign.Center)
      .onClick(() => { this.onDeleteFresh(f.id); })
    }
    .padding({ left: 8 })
    .height('100%')
  }

  build() {
    Column({ space: 12 }) {
      // 3-color Fresh Inventory Overview Card
      Column({ space: 10 }) {
        Row() {
          Text('保鲜库存')
            .fontSize(12.5)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.t.text2)
          Text(`${this.summary.activeFresh.length} 项在册`)
            .fontSize(12)
            .fontColor(this.t.text3)
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)

        Row({ space: 8 }) {
          Column({ space: 2 }) {
            Text(`${this.bucketCount('fresh')}`)
              .fontSize(20)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.t.freshInk)
            Text('新鲜')
              .fontSize(11.5)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.t.freshInk)
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Start)
          .padding({ left: 12, right: 10, top: 10, bottom: 10 })
          .backgroundColor(this.t.freshSoft)
          .border({ width: this.freshFilter === 'fresh' ? 1.5 : 0, color: this.t.freshInk, radius: 12 })
          .borderRadius(12)
          .onClick(() => { this.onFilterChange(this.freshFilter === 'fresh' ? 'all' : 'fresh'); })

          Column({ space: 2 }) {
            Text(`${this.bucketCount('soon')}`)
              .fontSize(20)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.t.warnInk)
            Text('临期')
              .fontSize(11.5)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.t.warnInk)
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Start)
          .padding({ left: 12, right: 10, top: 10, bottom: 10 })
          .backgroundColor(this.t.warnSoft)
          .border({ width: this.freshFilter === 'soon' ? 1.5 : 0, color: this.t.warnInk, radius: 12 })
          .borderRadius(12)
          .onClick(() => { this.onFilterChange(this.freshFilter === 'soon' ? 'all' : 'soon'); })

          Column({ space: 2 }) {
            Text(`${this.bucketCount('expired')}`)
              .fontSize(20)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.t.dangerInk)
            Text('过期')
              .fontSize(11.5)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.t.dangerInk)
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Start)
          .padding({ left: 12, right: 10, top: 10, bottom: 10 })
          .backgroundColor(this.t.dangerSoft)
          .border({ width: this.freshFilter === 'expired' ? 1.5 : 0, color: this.t.dangerInk, radius: 12 })
          .borderRadius(12)
          .onClick(() => { this.onFilterChange(this.freshFilter === 'expired' ? 'all' : 'expired'); })
        }
        .width('100%')
      }
      .width('100%')
      .padding(14)
      .backgroundColor(this.t.surface)
      .border({ width: 1, color: this.t.hairline, radius: 16 })
      .borderRadius(16)

      Scroll() {
        Row({ space: 8 }) {
          Text(`全部 ${this.bucketCount('all')}`)
            .fontSize(12).fontWeight(FontWeight.Medium)
            .fontColor(this.freshFilter === 'all' ? this.t.brandOnSolid : this.t.text2)
            .backgroundColor(this.freshFilter === 'all' ? this.t.brand : this.t.surface)
            .border({ width: 1, color: this.freshFilter === 'all' ? this.t.brand : this.t.hairline, radius: 16 })
            .borderRadius(16).padding({ left: 12, right: 12, top: 6, bottom: 6 })
            .onClick(() => { this.onFilterChange('all'); })

          Text(`已过期 ${this.bucketCount('expired')}`)
            .fontSize(12).fontWeight(FontWeight.Medium)
            .fontColor(this.freshFilter === 'expired' ? this.t.brandOnSolid : this.t.text2)
            .backgroundColor(this.freshFilter === 'expired' ? this.t.brand : this.t.surface)
            .border({ width: 1, color: this.freshFilter === 'expired' ? this.t.brand : this.t.hairline, radius: 16 })
            .borderRadius(16).padding({ left: 12, right: 12, top: 6, bottom: 6 })
            .onClick(() => { this.onFilterChange('expired'); })

          Text(`7天内 ${this.bucketCount('soon')}`)
            .fontSize(12).fontWeight(FontWeight.Medium)
            .fontColor(this.freshFilter === 'soon' ? this.t.brandOnSolid : this.t.text2)
            .backgroundColor(this.freshFilter === 'soon' ? this.t.brand : this.t.surface)
            .border({ width: 1, color: this.freshFilter === 'soon' ? this.t.brand : this.t.hairline, radius: 16 })
            .borderRadius(16).padding({ left: 12, right: 12, top: 6, bottom: 6 })
            .onClick(() => { this.onFilterChange('soon'); })

          Text(`正常 ${this.bucketCount('fresh')}`)
            .fontSize(12).fontWeight(FontWeight.Medium)
            .fontColor(this.freshFilter === 'fresh' ? this.t.brandOnSolid : this.t.text2)
            .backgroundColor(this.freshFilter === 'fresh' ? this.t.brand : this.t.surface)
            .border({ width: 1, color: this.freshFilter === 'fresh' ? this.t.brand : this.t.hairline, radius: 16 })
            .borderRadius(16).padding({ left: 12, right: 12, top: 6, bottom: 6 })
            .onClick(() => { this.onFilterChange('fresh'); })

          Text(this.bucketCount('done') > 0 ? `已用完 ${this.bucketCount('done')}` : '已用完')
            .fontSize(12).fontWeight(FontWeight.Medium)
            .fontColor(this.freshFilter === 'done' ? this.t.brandOnSolid : this.t.text2)
            .backgroundColor(this.freshFilter === 'done' ? this.t.brand : this.t.surface)
            .border({ width: 1, color: this.freshFilter === 'done' ? this.t.brand : this.t.hairline, radius: 16 })
            .borderRadius(16).padding({ left: 12, right: 12, top: 6, bottom: 6 })
            .onClick(() => { this.onFilterChange('done'); })
        }
      }
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
      .align(Alignment.Start)
      .width('100%')

      if (this.filtered().length === 0) {
        Column({ space: 10 }) {
          Text('当前筛选下没有保鲜记录')
            .fontSize(13)
            .fontColor(this.t.text2)
          if (this.freshFilter !== 'done') {
            Text('+ 记一件保鲜')
              .fontSize(12.5)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.t.brandInk)
              .backgroundColor(this.t.brandSoft)
              .padding({ left: 16, right: 16, top: 7, bottom: 7 })
              .borderRadius(10)
              .onClick(() => { this.onOpenAdd(); })
          }
        }
        .width('100%')
        .padding(24)
        .backgroundColor(this.t.surface)
        .border({ width: 1, color: this.t.hairlineStrong, style: BorderStyle.Dashed, radius: 16 })
        .borderRadius(16)
      } else {
        List({ space: 8 }) {
          ForEach(this.filtered(), (f: FreshRecord) => {
            ListItem() {
              FreshRowCard({ t: this.t, fresh: f, onEdit: this.onEditFresh, onConsume: this.onConsumeFresh })
            }
            .borderRadius(16)
            .clip(true)
            .swipeAction({
              end: {
                builder: () => {
                  this.buildSwipeActions(f)
                }
              }
            })
          }, (f: FreshRecord) => `fr_${f.id}_${f.qty}_${f.status}_${this.dataRev}`)
            .onMove((from: number, to: number) => {
              this.onReorder(from, to);
            })
        }
        .width('100%')
        .scrollBar(BarState.Off)
        .clip(false)
      }
    }
    .width('100%')
  }
}
