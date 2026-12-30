import {
  calcItemStats,
  formatIntMoney,
  formatMoney,
  getIconResource,
  ITEM_CATS,
  ItemRecord,
  ThemeMode
} from '../model/Models';
import { ThemeTokens } from '../theme/Theme';
import { isCutoutPhoto } from '../utils/MediaHelper';
import { ItemRowCard, stageGradientColors } from './Cards';

@Component
export struct ItemsTab {
  @Prop t: ThemeTokens;
  @Prop themeMode: ThemeMode;
  @Prop items: ItemRecord[];
  @Prop statusFilter: 'active' | 'retired';
  @Prop catFilter: string;
  @Prop viewMode: 'list' | 'grid';
  @Prop dataRev: number;

  onStatusChange: (status: 'active' | 'retired') => void = () => {};
  onCatChange: (cat: string) => void = () => {};
  onViewChange: (mode: 'list' | 'grid') => void = () => {};
  onOpenAdd: () => void = () => {};
  onEditItem: (it: ItemRecord) => void = () => {};
  onRetireItem: (id: number) => void = () => {};
  onReactivateItem: (id: number) => void = () => {};
  onDeleteItem: (id: number) => void = () => {};
  onReorder: (from: number, to: number) => void = () => {};

  private filtered(): ItemRecord[] {
    return this.items.filter((i: ItemRecord) => {
      if (i.status !== this.statusFilter) {
        return false;
      }
      if (this.catFilter !== '全部' && i.cat !== this.catFilter) {
        return false;
      }
      return true;
    });
  }

  private statusCount(status: 'active' | 'retired'): number {
    return this.items.filter((i: ItemRecord) => i.status === status).length;
  }

  private filteredTotal(): number {
    const list = this.filtered();
    let total = 0;
    for (let i = 0; i < list.length; i++) {
      total += list[i].price;
    }
    return total;
  }

  private filteredDaily(): number {
    const list = this.filtered();
    let daily = 0;
    for (let i = 0; i < list.length; i++) {
      daily += calcItemStats(list[i]).daily;
    }
    return daily;
  }

  @Builder
  private buildSwipeActions(it: ItemRecord) {
    Row({ space: 6 }) {
      if (it.status === 'active') {
        Column() {
          Text('送别')
            .fontSize(12)
            .fontWeight(FontWeight.Medium)
            .fontColor('#FFFFFF')
        }
        .width(56)
        .height('100%')
        .backgroundColor('#7A7066')
        .borderRadius(14)
        .justifyContent(FlexAlign.Center)
        .onClick(() => { this.onRetireItem(it.id); })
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
        .onClick(() => { this.onReactivateItem(it.id); })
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
      .onClick(() => { this.onDeleteItem(it.id); })
    }
    .padding({ left: 8 })
    .height('100%')
  }

  @Builder
  private buildContextMenu(it: ItemRecord) {
    Column({ space: 2 }) {
      if (it.status === 'active') {
        Row() {
          Text('送别（断舍离）')
            .fontSize(13.5)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.t.text1)
        }
        .width('100%')
        .padding({ left: 14, right: 14, top: 10, bottom: 10 })
        .borderRadius(10)
        .onClick(() => { this.onRetireItem(it.id); })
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
        .onClick(() => { this.onReactivateItem(it.id); })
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
      .onClick(() => { this.onDeleteItem(it.id); })
    }
    .width(156)
    .padding(6)
    .backgroundColor(this.t.surface)
    .border({ width: 1, color: this.t.hairline, radius: 16 })
    .borderRadius(16)
  }

  build() {
    Column({ space: 12 }) {
      Row() {
        Row({ space: 2 }) {
          Text(`在役 ${this.statusCount('active')}`)
            .fontSize(12).fontWeight(this.statusFilter === 'active' ? FontWeight.Medium : FontWeight.Regular)
            .fontColor(this.statusFilter === 'active' ? this.t.text1 : this.t.text2)
            .backgroundColor(this.statusFilter === 'active' ? this.t.surface : Color.Transparent)
            .borderRadius(8).padding({ left: 11, right: 11, top: 6, bottom: 6 })
            .onClick(() => { this.onStatusChange('active'); })

          Text(`断舍离 ${this.statusCount('retired')}`)
            .fontSize(12).fontWeight(this.statusFilter === 'retired' ? FontWeight.Medium : FontWeight.Regular)
            .fontColor(this.statusFilter === 'retired' ? this.t.text1 : this.t.text2)
            .backgroundColor(this.statusFilter === 'retired' ? this.t.surface : Color.Transparent)
            .borderRadius(8).padding({ left: 11, right: 11, top: 6, bottom: 6 })
            .onClick(() => { this.onStatusChange('retired'); })
        }
        .padding(3)
        .backgroundColor(this.t.subtle)
        .borderRadius(11)

        Row({ space: 2 }) {
          Text('列表')
            .fontSize(12).fontWeight(this.viewMode === 'list' ? FontWeight.Medium : FontWeight.Regular)
            .fontColor(this.viewMode === 'list' ? this.t.text1 : this.t.text2)
            .backgroundColor(this.viewMode === 'list' ? this.t.surface : Color.Transparent)
            .borderRadius(8).padding({ left: 11, right: 11, top: 6, bottom: 6 })
            .onClick(() => { this.onViewChange('list'); })

          Text('图墙')
            .fontSize(12).fontWeight(this.viewMode === 'grid' ? FontWeight.Medium : FontWeight.Regular)
            .fontColor(this.viewMode === 'grid' ? this.t.text1 : this.t.text2)
            .backgroundColor(this.viewMode === 'grid' ? this.t.surface : Color.Transparent)
            .borderRadius(8).padding({ left: 11, right: 11, top: 6, bottom: 6 })
            .onClick(() => { this.onViewChange('grid'); })
        }
        .padding(3)
        .backgroundColor(this.t.subtle)
        .borderRadius(11)
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)

      Scroll() {
        Row({ space: 8 }) {
          ForEach(ITEM_CATS, (c: string) => {
            Text(c)
              .fontSize(12)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.catFilter === c ? this.t.brandOnSolid : this.t.text2)
              .backgroundColor(this.catFilter === c ? this.t.brand : this.t.surface)
              .border({ width: 1, color: this.catFilter === c ? this.t.brand : this.t.hairline, radius: 16 })
              .borderRadius(16)
              .padding({ left: 12, right: 12, top: 6, bottom: 6 })
              .onClick(() => { this.onCatChange(c); })
          }, (c: string) => `${c}_${this.catFilter === c}_${this.themeMode}`)
        }
      }
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
      .align(Alignment.Start)
      .width('100%')

      if (this.filtered().length > 0) {
        Row() {
          Text(`当前 ${this.filtered().length} 件 · 总投入 ¥${formatIntMoney(this.filteredTotal())}`)
            .fontSize(12)
            .fontColor(this.t.text2)
            .layoutWeight(1)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
          Text(`¥${formatMoney(this.filteredDaily())}/天`)
            .fontSize(12)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.t.brandInk)
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)
        .alignItems(VerticalAlign.Center)
        .padding({ left: 12, right: 12, top: 8, bottom: 8 })
        .backgroundColor(this.t.surface)
        .border({ width: 1, color: this.t.hairline, radius: 12 })
        .borderRadius(12)
      }

      if (this.filtered().length === 0) {
        Column({ space: 10 }) {
          Text(this.statusFilter === 'active' ? '当前分类还没有好物' : '还没有断舍离记录')
            .fontSize(13)
            .fontColor(this.t.text2)
          if (this.statusFilter === 'active') {
            Text('+ 记一件好物')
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
      } else if (this.viewMode === 'grid') {
        Grid() {
          ForEach(this.filtered(), (it: ItemRecord) => {
            GridItem() {
              Column() {
                Stack() {
                  Column() {
                    if (it.photoPath.length > 0) {
                      Image(it.photoPath)
                        .width('100%')
                        .height('100%')
                        .padding(isCutoutPhoto(it.photoPath) ? { left: 4, right: 4, top: 8, bottom: 4 } : 0)
                        .objectFit(isCutoutPhoto(it.photoPath) ? ImageFit.Contain : ImageFit.Cover)
                    } else {
                      Column() {
                        Image(getIconResource(it.icon))
                          .width(36)
                          .height(36)
                      }
                      .width(66)
                      .height(66)
                      .borderRadius(20)
                      .backgroundColor(this.t.isDark ? '#CC2B2824' : '#E6FFFFFF')
                      .shadow({
                        radius: 14,
                        color: this.t.isDark ? '#33000000' : '#12231F1B',
                        offsetY: 5
                      })
                      .justifyContent(FlexAlign.Center)
                    }
                  }
                  .width('100%')
                  .height(148)
                  .borderRadius(15)
                  .linearGradient({
                    angle: 155,
                    colors: stageGradientColors(this.t.isDark)
                  })
                  .clip(true)
                  .justifyContent(FlexAlign.Center)

                  Text(`${calcItemStats(it).days}天`)
                    .fontSize(10.5)
                    .fontWeight(FontWeight.Medium)
                    .fontColor(this.t.freshInk)
                    .backgroundColor(this.t.isDark ? '#D9211F1C' : '#E6FFFFFF')
                    .borderRadius(99)
                    .padding({ left: 8, right: 8, top: 3, bottom: 3 })
                    .position({ right: 8, top: 8 })

                  if (it.location.length > 0) {
                    Text(it.location)
                      .fontSize(10)
                      .fontWeight(FontWeight.Medium)
                      .fontColor(this.t.text2)
                      .backgroundColor(this.t.isDark ? '#CC211F1C' : '#E0FFFFFF')
                      .borderRadius(6)
                      .padding({ left: 7, right: 7, top: 2, bottom: 2 })
                      .maxLines(1)
                      .position({ left: 8, bottom: 8 })
                  }
                }
                .width('100%')
                .padding({ left: 7, right: 7, top: 7 })

                Column({ space: 6 }) {
                  Text(it.name)
                    .fontSize(13.5)
                    .fontWeight(FontWeight.Medium)
                    .fontColor(this.t.text1)
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                  Row() {
                    if (calcItemStats(it).hasPrice) {
                      Row({ space: 1 }) {
                        Text(`¥${formatMoney(calcItemStats(it).daily)}`)
                          .fontSize(14)
                          .fontWeight(FontWeight.Bold)
                          .fontColor(this.t.brand)
                        Text('/天')
                          .fontSize(10)
                          .fontColor(this.t.text3)
                          .margin({ bottom: 1 })
                      }
                      .alignItems(VerticalAlign.Bottom)
                    } else {
                      Text('未记价')
                        .fontSize(11)
                        .fontColor(this.t.text3)
                    }
                    Text(it.status === 'retired' && calcItemStats(it).hasPrice
                      ? `净折 ¥${formatIntMoney(calcItemStats(it).net)}`
                      : (it.price > 0 ? `¥${formatIntMoney(it.price)}` : it.cat))
                      .fontSize(10.5)
                      .fontColor(this.t.text3)
                  }
                  .width('100%')
                  .justifyContent(FlexAlign.SpaceBetween)
                  .alignItems(VerticalAlign.Bottom)
                }
                .width('100%')
                .padding({ left: 11, right: 11, top: 10, bottom: 12 })
                .alignItems(HorizontalAlign.Start)
              }
              .width('100%')
              .backgroundColor(this.t.surface)
              .border({ width: this.t.isDark ? 1 : 0, color: this.t.hairline, radius: 20 })
              .borderRadius(20)
              .shadow({
                radius: 18,
                color: this.t.isDark ? '#30000000' : '#12231F1B',
                offsetY: 6
              })
              .clip(true)
              .onClick(() => { this.onEditItem(it); })
              .bindContextMenu(this.buildContextMenu(it), ResponseType.LongPress)
            }
          }, (it: ItemRecord) => `g_${it.id}_${it.photoPath}_${it.icon}_${this.dataRev}`)
        }
        .columnsTemplate('1fr 1fr')
        .columnsGap(12)
        .rowsGap(12)
        .width('100%')
      } else {
        List({ space: 8 }) {
          ForEach(this.filtered(), (it: ItemRecord) => {
            ListItem() {
              ItemRowCard({ t: this.t, item: it, onEdit: this.onEditItem })
            }
            .borderRadius(16)
            .clip(true)
            .swipeAction({
              end: {
                builder: () => {
                  this.buildSwipeActions(it)
                }
              }
            })
          }, (it: ItemRecord) => `l_${it.id}_${it.photoPath}_${this.dataRev}`)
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
