import {
  AvatarId,
  buildCompanionWhispers,
  calcFreshBucket,
  calcSubStats,
  cycleLabel,
  formatIntMoney,
  formatMoney,
  getAvatarResource,
  getIconResource,
  getShowcaseItems,
  ItemRecord,
  ReminderItem,
  SubRecord,
  SummaryData,
  todayStr
} from '../model/Models';
import { ThemeTokens } from '../theme/Theme';
import { ShowcaseCard, tagBg, tagInk } from './Cards';

@Component
export struct HomeTab {
  @Prop t: ThemeTokens;
  @Prop avatarId: AvatarId;
  @Prop summary: SummaryData;
  @Prop isAllEmpty: boolean;
  @Prop whisperOffset: number;
  @Prop dataRev: number;

  onCycleWhisper: () => void = () => {};
  onOpenAvatar: () => void = () => {};
  onOpenAdd: (mode: 'item' | 'sub' | 'fresh') => void = () => {};
  onGoItems: (grid: boolean) => void = () => {};
  onGoSubs: () => void = () => {};
  onGoFresh: () => void = () => {};
  onOpenPoster: () => void = () => {};
  onEditItem: (it: ItemRecord) => void = () => {};
  onRetireItem: (id: number) => void = () => {};
  onReactivateItem: (id: number) => void = () => {};
  onDeleteItem: (id: number) => void = () => {};
  onOpenFreshDetail: (id: number) => void = () => {};
  onRenewSub: (id: number) => void = () => {};
  onConsumeFresh: (id: number, delta: number) => void = () => {};

  private freshHealthLevel(): 'danger' | 'warn' | 'fresh' {
    let hasWarn = false;
    for (let i = 0; i < this.summary.activeFresh.length; i++) {
      const b = calcFreshBucket(this.summary.activeFresh[i]);
      if (b.left < 0) {
        return 'danger';
      }
      if (b.left <= 7) {
        hasWarn = true;
      }
    }
    return hasWarn ? 'warn' : 'fresh';
  }

  private freshHealthLabel(): string {
    const level = this.freshHealthLevel();
    if (level === 'danger') {
      return '有过期';
    }
    if (level === 'warn') {
      return '有临期';
    }
    return '新鲜';
  }

  private nextActiveSub(): SubRecord | undefined {
    if (this.summary.activeSubs.length === 0) {
      return undefined;
    }
    const sorted = this.summary.activeSubs.slice().sort((a: SubRecord, b: SubRecord) => {
      return a.nextDate < b.nextDate ? -1 : (a.nextDate > b.nextDate ? 1 : 0);
    });
    return sorted[0];
  }

  private whispers(): string[] {
    return buildCompanionWhispers(this.summary);
  }

  private whisperIndex(): number {
    const list = this.whispers();
    if (this.summary.reminders.length > 0 && this.summary.reminders[0].left <= 3 && this.whisperOffset === 0) {
      return 0;
    }
    const daySeed = parseInt(todayStr().replace(/-/g, ''), 10);
    return (daySeed + this.whisperOffset) % list.length;
  }

  @Builder
  private buildCompactSubRow(s: SubRecord) {
    Row() {
      Row({ space: 6 }) {
        Text(s.name)
          .fontSize(13)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.t.text1)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Text(`${cycleLabel(s.cycle, s.customDays)} ¥${s.price} · ${s.nextDate}`)
          .fontSize(11)
          .fontColor(this.t.text3)
          .maxLines(1)
      }
      .layoutWeight(1)
      .alignItems(VerticalAlign.Center)

      Text(`¥${formatMoney(calcSubStats(s).daily)}/天`)
        .fontSize(11)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.t.subInk)
        .backgroundColor(this.t.subSoft)
        .padding({ left: 7, right: 7, top: 3, bottom: 3 })
        .borderRadius(6)
    }
    .width('100%')
    .justifyContent(FlexAlign.SpaceBetween)
    .alignItems(VerticalAlign.Center)
    .onClick(() => {
      this.onGoSubs();
    })
  }

  build() {
    if (this.isAllEmpty) {
      Column({ space: 16 }) {
        Image(getAvatarResource(this.avatarId))
          .width(76)
          .height(76)
          .borderRadius(20)
          .border({ width: 1, color: this.t.hairline, radius: 20 })
          .clip(true)
          .onClick(() => { this.onOpenAvatar(); })

        Text('拾起生活里值得留下的物')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.t.text1)

        Text('集中记录衣物好物、周期订阅与保鲜到期。\n数据纯离线保存在本机，买新物前翻一眼更理性。')
          .fontSize(13)
          .fontColor(this.t.text2)
          .textAlign(TextAlign.Center)
          .lineHeight(20)

        Button('记下第一笔')
          .width('100%')
          .height(44)
          .borderRadius(12)
          .fontSize(14)
          .fontColor(this.t.brandOnSolid)
          .backgroundColor(this.t.brand)
          .onClick(() => { this.onOpenAdd('item'); })
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 32, bottom: 28 })
      .backgroundColor(this.t.surface)
      .border({ width: 1, color: this.t.hairline, radius: 20 })
      .borderRadius(20)
      .margin({ top: 8 })
    } else {
      Column({ space: 12 }) {
        // Speech Bubble pointing up to top-left Animal Avatar
        Column() {
          Row() {
            Stack() {
              Polygon({ width: 14, height: 8 })
                .points([[0, 8], [7, 1], [14, 8]])
                .fill(this.t.isDark ? '#2A231E' : '#FFFBF6')
              Polyline({ width: 14, height: 8 })
                .points([[0, 8], [7, 1], [14, 8]])
                .fillOpacity(0)
                .stroke(this.t.isDark ? '#543A2C' : '#E8CFC0')
                .strokeWidth(1)
                .strokeLineJoin(LineJoinStyle.Round)
            }
            .width(14)
            .height(8)
            .margin({ left: 12 })
          }
          .width('100%')
          .zIndex(2)
          .margin({ bottom: -1 })

          Column({ space: 6 }) {
            Text(this.whispers()[this.whisperIndex()])
              .fontSize(12.5)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.t.text1)
              .lineHeight(18)
              .width('100%')
              .maxLines(2)
              .textOverflow({ overflow: TextOverflow.Ellipsis })

            if (this.whispers().length > 1) {
              Row({ space: 4 }) {
                ForEach(this.whispers(), (_msg: string, idx: number) => {
                  Column()
                    .width(idx === this.whisperIndex() ? 12 : 4)
                    .height(4)
                    .borderRadius(2)
                    .backgroundColor(idx === this.whisperIndex() ? this.t.brand : this.t.hairlineStrong)
                }, (_msg: string, idx: number) => `wd_${idx}_${this.whisperIndex()}_${this.dataRev}`)
              }
              .width('100%')
              .justifyContent(FlexAlign.End)
            }
          }
          .width('100%')
          .padding({ left: 14, right: 14, top: 10, bottom: 9 })
          .backgroundColor(this.t.isDark ? '#2A231E' : '#FFFBF6')
          .border({ width: 1, color: this.t.isDark ? '#543A2C' : '#E8CFC0', radius: 16 })
          .borderRadius(16)
          .shadow({
            radius: 12,
            color: this.t.isDark ? '#40000000' : '#16231F1B',
            offsetX: 0,
            offsetY: 3
          })
          .zIndex(1)
        }
        .width('100%')
        .margin({ top: -4 })
        .stateStyles({
          normal: { .scale({ x: 1, y: 1 }).opacity(1) },
          pressed: { .scale({ x: 0.985, y: 0.985 }).opacity(0.92) }
        })
        .animation({ duration: 140, curve: Curve.EaseOut })
        .onClick(() => { this.onCycleWhisper(); })

        // Asymmetric Warm Terracotta Bento Summary
        Row({ space: 9 }) {
          Column() {
            Text('今日日均总花销')
              .fontSize(12)
              .fontColor('#E6FFFFFF')
            Text(`¥${formatMoney(this.summary.totalDaily)}`)
              .fontSize(26)
              .maxFontSize(26)
              .minFontSize(17)
              .maxLines(1)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FFFFFF')
              .margin({ top: 6, bottom: 4 })
            Text(`在役 ${this.summary.activeItems.length} 件 · 总投入 ¥${formatIntMoney(this.summary.itemTotal)}`)
              .fontSize(11)
              .fontColor('#E0FFFFFF')
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
          }
          .layoutWeight(135)
          .height(124)
          .padding({ left: 15, right: 14, top: 15, bottom: 14 })
          .borderRadius(18)
          .linearGradient({
            angle: 155,
            colors: this.t.isDark
              ? [['#B85525', 0.0], ['#8E3F18', 1.0]]
              : [['#CF6B39', 0.0], ['#B85525', 1.0]]
          })
          .justifyContent(FlexAlign.SpaceBetween)
          .alignItems(HorizontalAlign.Start)
          .onClick(() => { this.onGoItems(false); })

          Column({ space: 8 }) {
            Row() {
              Column({ space: 2 }) {
                Text('固定订阅')
                  .fontSize(11)
                  .fontColor(this.t.text3)
                Text(`¥${Math.round(this.summary.subMonthly)}/月`)
                  .fontSize(15)
                  .maxFontSize(15)
                  .minFontSize(12)
                  .maxLines(1)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(this.t.subInk)
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)

              Text(`${this.summary.activeSubs.length} 项`)
                .fontSize(10.5)
                .fontWeight(FontWeight.Medium)
                .fontColor(this.t.subInk)
                .backgroundColor(this.t.subSoft)
                .padding({ left: 7, right: 7, top: 3, bottom: 3 })
                .borderRadius(6)
            }
            .width('100%')
            .layoutWeight(1)
            .padding({ left: 12, right: 11, top: 10, bottom: 10 })
            .backgroundColor(this.t.surface)
            .border({ width: 1, color: this.t.hairline, radius: 15 })
            .borderRadius(15)
            .alignItems(VerticalAlign.Center)
            .onClick(() => { this.onGoSubs(); })

            Row() {
              Column({ space: 2 }) {
                Text('保鲜库存')
                  .fontSize(11)
                  .fontColor(this.t.text3)
                Text(`${this.summary.activeFresh.length} 件`)
                  .fontSize(15)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(this.t.freshInk)
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)

              Text(this.freshHealthLabel())
                .fontSize(10.5)
                .fontWeight(FontWeight.Medium)
                .fontColor(tagInk(this.t, this.freshHealthLevel()))
                .backgroundColor(tagBg(this.t, this.freshHealthLevel()))
                .padding({ left: 7, right: 7, top: 3, bottom: 3 })
                .borderRadius(6)
            }
            .width('100%')
            .layoutWeight(1)
            .padding({ left: 12, right: 11, top: 10, bottom: 10 })
            .backgroundColor(this.t.surface)
            .border({ width: 1, color: this.t.hairline, radius: 15 })
            .borderRadius(15)
            .alignItems(VerticalAlign.Center)
            .onClick(() => { this.onGoFresh(); })
          }
          .layoutWeight(100)
          .height(124)
        }
        .width('100%')

        // Visual Photo Showcase
        if (this.summary.activeItems.length > 0) {
          Row() {
            Text('最值陪伴 · 好物橱窗')
              .fontSize(14)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.t.text1)
            Row({ space: 10 }) {
              Text('生成年鉴')
                .fontSize(11)
                .fontWeight(FontWeight.Medium)
                .fontColor(this.t.brandInk)
                .backgroundColor(this.t.brandSoft)
                .padding({ left: 8, right: 8, top: 3, bottom: 3 })
                .borderRadius(99)
                .onClick(() => { this.onOpenPoster(); })
              Text('进入图墙 →')
                .fontSize(12)
                .fontWeight(FontWeight.Medium)
                .fontColor(this.t.brandInk)
                .onClick(() => { this.onGoItems(true); })
            }
            .alignItems(VerticalAlign.Center)
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceBetween)
          .alignItems(VerticalAlign.Center)
          .margin({ top: 2 })

          Row({ space: 8 }) {
            ForEach(getShowcaseItems(this.summary.activeItems), (it: ItemRecord) => {
              Column() {
                ShowcaseCard({
                  t: this.t,
                  item: it,
                  onEdit: this.onEditItem,
                  onRetire: this.onRetireItem,
                  onReactivate: this.onReactivateItem,
                  onDelete: this.onDeleteItem
                })
              }
              .layoutWeight(1)
            }, (it: ItemRecord) => `sc_${it.id}_${it.photoPath}_${this.dataRev}`)

            if (getShowcaseItems(this.summary.activeItems).length === 1) {
              Blank().layoutWeight(1)
              Blank().layoutWeight(1)
            } else if (getShowcaseItems(this.summary.activeItems).length === 2) {
              Blank().layoutWeight(1)
            }
          }
          .width('100%')
          .alignItems(VerticalAlign.Top)
        }

        // Compact Reminders & Active Subscription Section
        Row() {
          Text('近期提醒 & 订阅')
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.t.text1)
          Text(this.summary.reminders.length > 0 ? `${this.summary.reminders.length} 项待处理` : '14 天内无临期')
            .fontSize(11.5)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.summary.reminders.length > 0 ? this.t.warnInk : this.t.freshInk)
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)
        .alignItems(VerticalAlign.Center)
        .margin({ top: 2 })

        if (this.summary.reminders.length > 0) {
          Column({ space: 8 }) {
            ForEach(this.summary.reminders, (r: ReminderItem) => {
              Row({ space: 12 }) {
                Column() {
                  Image(getIconResource(r.icon))
                    .width(22)
                    .height(22)
                }
                .width(44)
                .height(44)
                .borderRadius(12)
                .backgroundColor(r.kind === 'fresh' ? this.t.freshSoft : this.t.subSoft)
                .justifyContent(FlexAlign.Center)

                Column({ space: 4 }) {
                  Text(r.name)
                    .fontSize(14)
                    .fontWeight(FontWeight.Medium)
                    .fontColor(this.t.text1)
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                  Row({ space: 6 }) {
                    if (r.location.length > 0) {
                      Text(r.location)
                        .fontSize(11)
                        .fontColor(this.t.text2)
                        .backgroundColor(this.t.subtle)
                        .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                        .borderRadius(6)
                    }
                    Text(r.meta)
                      .fontSize(12)
                      .fontColor(this.t.text2)
                      .maxLines(1)
                  }
                }
                .layoutWeight(1)
                .alignItems(HorizontalAlign.Start)

                Column({ space: 6 }) {
                  Text(r.tag)
                    .fontSize(11)
                    .fontWeight(FontWeight.Medium)
                    .fontColor(tagInk(this.t, r.level))
                    .backgroundColor(tagBg(this.t, r.level))
                    .padding({ left: 8, right: 8, top: 3, bottom: 3 })
                    .borderRadius(6)

                  if (r.kind === 'sub') {
                    Text('续费')
                      .fontSize(12)
                      .fontColor(this.t.text1)
                      .backgroundColor(this.t.subtle)
                      .border({ width: 1, color: this.t.hairline, radius: 8 })
                      .borderRadius(8)
                      .padding({ left: 10, right: 10, top: 4, bottom: 4 })
                      .onClick(() => { this.onRenewSub(r.id); })
                  } else {
                    Row({ space: 6 }) {
                      Text(r.qty <= 1 ? '用完' : '−1')
                        .fontSize(12)
                        .fontColor(this.t.text1)
                        .backgroundColor(this.t.subtle)
                        .border({ width: 1, color: this.t.hairline, radius: 8 })
                        .borderRadius(8)
                        .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                        .onClick(() => { this.onConsumeFresh(r.id, -1); })
                      Text('+1')
                        .fontSize(12)
                        .fontColor(this.t.text1)
                        .backgroundColor(this.t.subtle)
                        .border({ width: 1, color: this.t.hairline, radius: 8 })
                        .borderRadius(8)
                        .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                        .onClick(() => { this.onConsumeFresh(r.id, 1); })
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
              .onClick(() => {
                if (r.kind === 'fresh') {
                  this.onOpenFreshDetail(r.id);
                } else {
                  this.onGoSubs();
                }
              })
            }, (r: ReminderItem) => `${r.kind}_${r.id}_${r.tag}_${this.dataRev}`)
          }
          .width('100%')
        } else {
          Column({ space: 10 }) {
            if (this.nextActiveSub() !== undefined) {
              this.buildCompactSubRow(this.nextActiveSub() as SubRecord)
              Column()
                .width('100%')
                .height(1)
                .backgroundColor(this.t.subtle)
            }
            Row() {
              Text(this.summary.activeFresh.length > 0 ? '保鲜库存都在赏味期内' : '暂无保鲜记录，可按到期日追踪')
                .fontSize(12.5)
                .fontColor(this.t.text2)
              Text(this.summary.activeFresh.length > 0 ? '看保鲜 →' : '去记保鲜 →')
                .fontSize(12)
                .fontWeight(FontWeight.Medium)
                .fontColor(this.t.brandInk)
                .onClick(() => {
                  if (this.summary.activeFresh.length > 0) {
                    this.onGoFresh();
                  } else {
                    this.onOpenAdd('fresh');
                  }
                })
            }
            .width('100%')
            .justifyContent(FlexAlign.SpaceBetween)
            .alignItems(VerticalAlign.Center)
          }
          .width('100%')
          .padding({ left: 14, right: 14, top: 12, bottom: 12 })
          .backgroundColor(this.t.surface)
          .border({ width: 1, color: this.t.hairline, radius: 15 })
          .borderRadius(15)
        }
      }
      .width('100%')
    }
  }
}
