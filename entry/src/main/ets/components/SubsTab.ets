import { formatIntMoney, formatMoney, SubRecord, SummaryData } from '../model/Models';
import { ThemeTokens } from '../theme/Theme';
import { SubRowCard } from './Cards';

@Component
export struct SubsTab {
  @Prop t: ThemeTokens;
  @Prop subs: SubRecord[];
  @Prop summary: SummaryData;
  @Prop dataRev: number;

  onOpenAdd: () => void = () => {};
  onEditSub: (s: SubRecord) => void = () => {};
  onRenewSub: (id: number) => void = () => {};
  onToggleSub: (id: number) => void = () => {};
  onDeleteSub: (id: number) => void = () => {};
  onReorder: (from: number, to: number) => void = () => {};

  private sortedSubs(): SubRecord[] {
    const active = this.subs.filter((s: SubRecord) => s.status === 'active');
    const stopped = this.subs.filter((s: SubRecord) => s.status !== 'active');
    return active.concat(stopped);
  }

  @Builder
  private buildSwipeActions(s: SubRecord) {
    Row({ space: 6 }) {
      if (s.status === 'active') {
        Column() {
          Text('续费')
            .fontSize(12)
            .fontWeight(FontWeight.Medium)
            .fontColor('#FFFFFF')
        }
        .width(56)
        .height('100%')
        .backgroundColor(this.t.brand)
        .borderRadius(14)
        .justifyContent(FlexAlign.Center)
        .onClick(() => { this.onRenewSub(s.id); })
      }

      Column() {
        Text(s.status === 'active' ? '停订' : '恢复')
          .fontSize(12)
          .fontWeight(FontWeight.Medium)
          .fontColor('#FFFFFF')
      }
      .width(56)
      .height('100%')
      .backgroundColor('#7A7066')
      .borderRadius(14)
      .justifyContent(FlexAlign.Center)
      .onClick(() => { this.onToggleSub(s.id); })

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
      .onClick(() => { this.onDeleteSub(s.id); })
    }
    .padding({ left: 8 })
    .height('100%')
  }

  build() {
    Column({ space: 12 }) {
      Column({ space: 10 }) {
        Row() {
          Column({ space: 4 }) {
            Text('月均固定订阅')
              .fontSize(12)
              .fontColor(this.t.text2)
            Row({ space: 3 }) {
              Text(`¥${Math.round(this.summary.subMonthly)}`)
                .fontSize(26)
                .fontWeight(FontWeight.Bold)
                .fontColor(this.t.text1)
              Text('/月')
                .fontSize(13)
                .fontColor(this.t.text2)
                .margin({ bottom: 3 })
            }
            .alignItems(VerticalAlign.Bottom)
          }
          .alignItems(HorizontalAlign.Start)

          Column({ space: 4 }) {
            Text('折合每年')
              .fontSize(11.5)
              .fontColor(this.t.text3)
            Text(`¥${formatIntMoney(this.summary.subMonthly * 12)}`)
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.t.subInk)
          }
          .alignItems(HorizontalAlign.End)
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)
        .alignItems(VerticalAlign.Top)

        Column()
          .width('100%')
          .height(1)
          .backgroundColor(this.t.isDark ? '#3D3456' : '#E6DEF3')

        Row() {
          Text(`生效 ${this.summary.activeSubs.length} 项`)
            .fontSize(11.5)
            .fontColor(this.t.text2)
          Text(`折合 ¥${formatMoney(this.summary.subDaily)}/天`)
            .fontSize(11.5)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.t.subInk)
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 15, bottom: 13 })
      .borderRadius(18)
      .linearGradient({
        angle: 155,
        colors: this.t.isDark
          ? [['#292338', 0.0], ['#211C2E', 1.0]]
          : [['#F8F5FD', 0.0], ['#F1ECFA', 1.0]]
      })
      .border({ width: 1, color: this.t.isDark ? '#3D3456' : '#E3DAF2', radius: 18 })

      if (this.subs.length === 0) {
        Column({ space: 10 }) {
          Text('还没有订阅记录')
            .fontSize(13)
            .fontColor(this.t.text2)
          Text('+ 记一项订阅')
            .fontSize(12.5)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.t.brandInk)
            .backgroundColor(this.t.brandSoft)
            .padding({ left: 16, right: 16, top: 7, bottom: 7 })
            .borderRadius(10)
            .onClick(() => { this.onOpenAdd(); })
        }
        .width('100%')
        .padding(24)
        .backgroundColor(this.t.surface)
        .border({ width: 1, color: this.t.hairlineStrong, style: BorderStyle.Dashed, radius: 16 })
        .borderRadius(16)
      } else {
        List({ space: 8 }) {
          ForEach(this.sortedSubs(), (s: SubRecord) => {
            ListItem() {
              SubRowCard({ t: this.t, sub: s, onEdit: this.onEditSub })
            }
            .borderRadius(16)
            .clip(true)
            .swipeAction({
              end: {
                builder: () => {
                  this.buildSwipeActions(s)
                }
              }
            })
          }, (s: SubRecord) => `sub_${s.id}_${s.nextDate}_${s.status}_${this.dataRev}`)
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
