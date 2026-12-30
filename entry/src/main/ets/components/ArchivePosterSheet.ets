import { common } from '@kit.AbilityKit';
import { image } from '@kit.ImageKit';
import {
  AppData,
  ArchivePosterData,
  AvatarId,
  buildArchivePosterData,
  calcItemStats,
  cycleLabel,
  formatIntMoney,
  formatMoney,
  getAvatarResource,
  getIconResource,
  ItemRecord,
  pad2,
  PosterCategoryShare,
  SubRecord,
  SummaryData
} from '../model/Models';
import { getTheme, ThemeTokens } from '../theme/Theme';
import { isCutoutPhoto, savePixelMapToGallery } from '../utils/MediaHelper';
import { stageGradientColors } from './Cards';

const POSTER_NODE_ID = 'shiwuji_archive_poster';

@Component
export struct ArchivePosterSheet {
  @Prop t: ThemeTokens;
  @Prop bottomAvoidVp: number;
  @Prop avatarId: AvatarId;
  @Prop appData: AppData;
  @Prop summary: SummaryData;

  onToast: (msg: string) => void = () => {};
  onErrorToast: (msg: string) => void = () => {};

  @State posterDark: boolean = false;
  @State hidePrices: boolean = false;
  @State isSaving: boolean = false;

  aboutToAppear(): void {
    this.posterDark = this.t.isDark;
  }

  private pt(): ThemeTokens {
    return getTheme(this.posterDark);
  }

  private posterStats(): ArchivePosterData {
    return buildArchivePosterData(this.appData);
  }

  private activeItemRows(): ItemRecord[][] {
    const list = this.summary.activeItems;
    const rows: ItemRecord[][] = [];
    for (let i = 0; i < list.length; i += 3) {
      rows.push(list.slice(i, i + 3));
    }
    return rows;
  }

  private getCtx(): common.UIAbilityContext {
    return this.getUIContext().getHostContext() as common.UIAbilityContext;
  }

  private async captureAndSave(): Promise<void> {
    if (this.isSaving) {
      return;
    }
    this.isSaving = true;
    let pixelMap: image.PixelMap | null = null;
    try {
      pixelMap = await this.getUIContext().getComponentSnapshot().get(POSTER_NODE_ID, {
        scale: 2,
        waitUntilRenderFinished: true
      });
      const ok = await savePixelMapToGallery(this.getCtx(), pixelMap);
      if (ok) {
        this.onToast('已保存高清年鉴海报到相册');
      } else {
        this.onErrorToast('保存相册失败，请重试');
      }
    } catch (_e) {
      this.onErrorToast('海报渲染失败，请重试');
    } finally {
      if (pixelMap) {
        try {
          pixelMap.release();
        } catch (_e) {}
      }
      this.isSaving = false;
    }
  }

  @Builder
  private buildGalleryCell(it: ItemRecord, index: number) {
    Column() {
      Stack() {
        Column() {
          if (it.photoPath.length > 0) {
            Image(it.photoPath)
              .width('100%')
              .height('100%')
              .padding(isCutoutPhoto(it.photoPath) ? 4 : 0)
              .objectFit(isCutoutPhoto(it.photoPath) ? ImageFit.Contain : ImageFit.Cover)
          } else {
            Column() {
              Image(getIconResource(it.icon))
                .width(22)
                .height(22)
            }
            .width(42)
            .height(42)
            .borderRadius(12)
            .backgroundColor(this.posterDark ? '#E02B2824' : '#F0FFFFFF')
            .shadow({
              radius: 8,
              color: this.posterDark ? '#33000000' : '#12231F1B',
              offsetY: 3
            })
            .justifyContent(FlexAlign.Center)
          }
        }
        .width('100%')
        .height(84)
        .borderRadius(10)
        .linearGradient({
          angle: 155,
          colors: stageGradientColors(this.posterDark)
        })
        .clip(true)
        .justifyContent(FlexAlign.Center)

        Text(`NO.${pad2(index + 1)}`)
          .fontSize(8)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.posterDark ? '#8C8379' : '#8C8278')
          .position({ left: 5, top: 4 })

        Text(`${calcItemStats(it).days}天`)
          .fontSize(8.5)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.pt().freshInk)
          .backgroundColor(this.posterDark ? '#D9211F1C' : '#EBFFFFFF')
          .borderRadius(99)
          .padding({ left: 5, right: 5, top: 1.5, bottom: 1.5 })
          .position({ right: 4, top: 4 })
      }
      .width('100%')

      Column({ space: 2 }) {
        Text(it.name)
          .fontSize(10.5)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.pt().text1)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Row() {
          if (this.hidePrices) {
            Text(it.cat)
              .fontSize(9.5)
              .fontColor(this.pt().text3)
          } else if (calcItemStats(it).hasPrice) {
            Row({ space: 1 }) {
              Text(`¥${formatMoney(calcItemStats(it).daily)}`)
                .fontSize(10.5)
                .fontWeight(FontWeight.Bold)
                .fontColor(this.pt().brand)
              Text('/天')
                .fontSize(8.5)
                .fontColor(this.pt().text3)
            }
            .alignItems(VerticalAlign.Bottom)

            Text(`¥${formatIntMoney(it.price)}`)
              .fontSize(8.5)
              .fontColor(this.pt().text3)
              .maxLines(1)
          } else {
            Text(it.cat)
              .fontSize(9.5)
              .fontColor(this.pt().text3)
          }
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)
        .alignItems(VerticalAlign.Bottom)
      }
      .width('100%')
      .padding({ left: 4, right: 4, top: 6, bottom: 3 })
      .alignItems(HorizontalAlign.Start)
    }
    .layoutWeight(1)
    .padding(4)
    .backgroundColor(this.pt().surface)
    .border({ width: 1, color: this.posterDark ? '#332E29' : '#EAE2D6', radius: 13 })
    .borderRadius(13)
  }

  @Builder
  private buildPosterCanvas() {
    Column({ space: 14 }) {
      // 1. Editorial Masthead
      Row() {
        Column({ space: 2 }) {
          Text('SHIWUJI · ARCHIVE')
            .fontSize(9.5)
            .fontWeight(FontWeight.Bold)
            .letterSpacing(2.2)
            .fontColor(this.pt().brand)
          Text('我的拾物年鉴')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.pt().text1)
        }
        .alignItems(HorizontalAlign.Start)

        Row({ space: 8 }) {
          Column({ space: 1 }) {
            Text(this.posterStats().monthLabel)
              .fontSize(11)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.pt().text1)
            Text(`累计陪伴 ${formatIntMoney(this.posterStats().totalCompanionDays)} 天`)
              .fontSize(9.5)
              .fontColor(this.pt().text3)
          }
          .alignItems(HorizontalAlign.End)

          Image(getAvatarResource(this.avatarId))
            .width(38)
            .height(38)
            .borderRadius(11)
            .border({ width: 1.5, color: this.posterDark ? '#E89268' : '#231F1B', radius: 11 })
            .clip(true)
        }
        .alignItems(VerticalAlign.Center)
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
      .alignItems(VerticalAlign.Center)
      .padding({ bottom: 10 })
      .border({ width: { bottom: 2 }, color: this.posterDark ? '#3A342E' : '#231F1B' })

      // 2. Typographic Hero KPI + Category Asset Distribution Bar
      Column({ space: 12 }) {
        Row() {
          Column({ space: 3 }) {
            Text(this.hidePrices ? '在役好物总览' : '今日日均总花销（含订阅）')
              .fontSize(10.5)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.pt().text3)
            Row({ space: 2 }) {
              Text(this.hidePrices ? `${this.summary.activeItems.length} 件` : `¥${formatMoney(this.summary.totalDaily)}`)
                .fontSize(30)
                .maxFontSize(30)
                .minFontSize(20)
                .maxLines(1)
                .fontWeight(FontWeight.Bold)
                .fontColor(this.pt().brand)
              Text(this.hidePrices ? '在役好物' : '/天')
                .fontSize(12)
                .fontWeight(FontWeight.Medium)
                .fontColor(this.pt().text3)
                .margin({ bottom: 4 })
            }
            .alignItems(VerticalAlign.Bottom)
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)

          Row({ space: 12 }) {
            Column({ space: 2 }) {
              Text('在役好物').fontSize(9.5).fontColor(this.pt().text3)
              Text(`${this.summary.activeItems.length} 件`).fontSize(13).fontWeight(FontWeight.Bold).fontColor(this.pt().text1)
            }
            .alignItems(HorizontalAlign.End)

            if (!this.hidePrices) {
              Column({ space: 2 }) {
                Text('总投入').fontSize(9.5).fontColor(this.pt().text3)
                Text(`¥${formatIntMoney(this.summary.itemTotal)}`).fontSize(13).fontWeight(FontWeight.Bold).fontColor(this.pt().text1)
              }
              .alignItems(HorizontalAlign.End)

              if (this.summary.activeSubs.length > 0) {
                Column({ space: 2 }) {
                  Text('固定订阅').fontSize(9.5).fontColor(this.pt().text3)
                  Text(`¥${Math.round(this.summary.subMonthly)}/月`).fontSize(13).fontWeight(FontWeight.Bold).fontColor(this.pt().subInk)
                }
                .alignItems(HorizontalAlign.End)
              }
            }
          }
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)
        .alignItems(VerticalAlign.Bottom)

        if (this.posterStats().categoryShares.length > 0) {
          Column({ space: 6 }) {
            Row({ space: 2 }) {
              ForEach(this.posterStats().categoryShares, (share: PosterCategoryShare) => {
                Column()
                  .layoutWeight(share.percent)
                  .height(7)
                  .backgroundColor(share.color)
                  .borderRadius(4)
              }, (share: PosterCategoryShare) => `bar_${share.cat}_${share.percent}`)
            }
            .width('100%')

            Row() {
              ForEach(this.posterStats().categoryShares, (share: PosterCategoryShare) => {
                Row({ space: 4 }) {
                  Column().width(6).height(6).borderRadius(3).backgroundColor(share.color)
                  Text(`${share.cat} ${share.percent}%`)
                    .fontSize(9.5)
                    .fontColor(this.pt().text2)
                }
              }, (share: PosterCategoryShare) => `leg_${share.cat}_${share.percent}`)
            }
            .width('100%')
            .justifyContent(FlexAlign.SpaceBetween)
          }
          .width('100%')
          .padding({ top: 10 })
          .border({ width: { top: 1 }, color: this.pt().subtle })
        }
      }
      .width('100%')
      .padding(14)
      .backgroundColor(this.pt().surface)
      .border({ width: 1, color: this.pt().hairline, radius: 16 })
      .borderRadius(16)

      // 3. Dual Champion Highlights
      if (this.posterStats().longestItem !== null) {
        Row({ space: 8 }) {
          Row() {
            Column({ space: 2 }) {
              Text('最长陪伴')
                .fontSize(9.5)
                .fontWeight(FontWeight.Bold)
                .fontColor(this.pt().brandInk)
              Text(this.posterStats().longestItem!.name)
                .fontSize(11.5)
                .fontWeight(FontWeight.Bold)
                .fontColor(this.pt().text1)
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)

            Text(`${this.posterStats().longestDays} 天`)
              .fontSize(10.5)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.pt().brand)
              .backgroundColor(this.pt().brandSoft)
              .padding({ left: 7, right: 7, top: 3, bottom: 3 })
              .borderRadius(99)
          }
          .layoutWeight(1)
          .padding({ left: 10, right: 9, top: 9, bottom: 9 })
          .backgroundColor(this.posterDark ? '#26201B' : '#FFFBF6')
          .border({ width: 1, color: this.posterDark ? '#4A3428' : '#E8CFC0', radius: 12 })
          .borderRadius(12)
          .alignItems(VerticalAlign.Center)

          if (this.posterStats().cheapestItem !== null && !this.hidePrices) {
            Row() {
              Column({ space: 2 }) {
                Text('日均最省')
                  .fontSize(9.5)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(this.pt().freshInk)
                Text(this.posterStats().cheapestItem!.name)
                  .fontSize(11.5)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(this.pt().text1)
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)

              Text(`¥${formatMoney(this.posterStats().cheapestDaily)}/天`)
                .fontSize(10.5)
                .fontWeight(FontWeight.Bold)
                .fontColor(this.pt().freshInk)
                .backgroundColor(this.pt().freshSoft)
                .padding({ left: 7, right: 7, top: 3, bottom: 3 })
                .borderRadius(99)
            }
            .layoutWeight(1)
            .padding({ left: 10, right: 9, top: 9, bottom: 9 })
            .backgroundColor(this.posterDark ? '#1B2821' : '#F4FAF6')
            .border({ width: 1, color: this.posterDark ? '#294436' : '#CDE6D6', radius: 12 })
            .borderRadius(12)
            .alignItems(VerticalAlign.Center)
          }
        }
        .width('100%')
      }

      // 4. Complete 3-Column Active Gallery
      if (this.summary.activeItems.length > 0) {
        Row() {
          Text('COLLECTION · 全部在役展柜')
            .fontSize(10)
            .fontWeight(FontWeight.Bold)
            .letterSpacing(1.2)
            .fontColor(this.pt().text2)
          Text(`共 ${this.summary.activeItems.length} 件`)
            .fontSize(10)
            .fontColor(this.pt().text3)
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)

        Column({ space: 8 }) {
          ForEach(this.activeItemRows(), (row: ItemRecord[], rowIdx: number) => {
            Row({ space: 8 }) {
              ForEach(row, (it: ItemRecord, colIdx: number) => {
                this.buildGalleryCell(it, rowIdx * 3 + colIdx)
              }, (it: ItemRecord) => `pg_${it.id}_${this.posterDark}_${this.hidePrices}`)

              if (row.length === 1) {
                Blank().layoutWeight(1)
                Blank().layoutWeight(1)
              } else if (row.length === 2) {
                Blank().layoutWeight(1)
              }
            }
            .width('100%')
            .alignItems(VerticalAlign.Top)
          }, (_row: ItemRecord[], rowIdx: number) => `prow_${rowIdx}_${this.summary.activeItems.length}_${this.posterDark}_${this.hidePrices}`)
        }
        .width('100%')
      }

      // 5. Subscriptions & Retired Achievements Strip
      if (this.summary.activeSubs.length > 0 || this.posterStats().retiredCount > 0) {
        Row({ space: 8 }) {
          if (this.summary.activeSubs.length > 0) {
            Column({ space: 6 }) {
              Row() {
                Text(`周期订阅 · ${this.summary.activeSubs.length} 项`)
                  .fontSize(10)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(this.pt().subInk)
                if (!this.hidePrices) {
                  Text(`¥${formatIntMoney(this.summary.subMonthly * 12)}/年`)
                    .fontSize(11)
                    .fontWeight(FontWeight.Bold)
                    .fontColor(this.pt().text1)
                }
              }
              .width('100%')
              .justifyContent(FlexAlign.SpaceBetween)

              Flex({ wrap: FlexWrap.Wrap }) {
                ForEach(this.summary.activeSubs.slice(0, 4), (s: SubRecord) => {
                  Text(this.hidePrices ? s.name : `${s.name} ¥${s.price}/${cycleLabel(s.cycle, s.customDays).replace('每', '')}`)
                    .fontSize(9)
                    .fontColor(this.pt().subInk)
                    .backgroundColor(this.posterDark ? '#322A47' : '#CCFFFFFF')
                    .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                    .borderRadius(5)
                    .margin({ right: 4, bottom: 4 })
                }, (s: SubRecord) => `psub_${s.id}_${this.hidePrices}`)
                if (this.summary.activeSubs.length > 4) {
                  Text(`+${this.summary.activeSubs.length - 4}项`)
                    .fontSize(9)
                    .fontColor(this.pt().text3)
                    .padding({ left: 4, top: 2 })
                }
              }
            }
            .layoutWeight(135)
            .padding(10)
            .backgroundColor(this.posterDark ? '#252033' : '#F6F2FC')
            .border({ width: 1, color: this.posterDark ? '#3D3456' : '#E3DAF2', radius: 12 })
            .borderRadius(12)
            .alignItems(HorizontalAlign.Start)
          }

          if (this.posterStats().retiredCount > 0) {
            Column({ space: 6 }) {
              Row() {
                Text('断舍离成就')
                  .fontSize(10)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(this.pt().text2)
                Text(`${this.posterStats().retiredCount} 件`)
                  .fontSize(11)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(this.pt().text1)
              }
              .width('100%')
              .justifyContent(FlexAlign.SpaceBetween)

              Text(this.posterStats().retiredResaleTotal > 0 && !this.hidePrices
                ? `出闲置回血 ¥${formatIntMoney(this.posterStats().retiredResaleTotal)}`
                : '告别旧物 · 轻装前行')
                .fontSize(9.5)
                .fontColor(this.pt().text2)
                .backgroundColor(this.posterDark ? '#2E2A26' : '#CCFFFFFF')
                .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                .borderRadius(5)
            }
            .layoutWeight(100)
            .padding(10)
            .backgroundColor(this.posterDark ? '#24211E' : '#F4EFE8')
            .border({ width: 1, color: this.posterDark ? '#36312C' : '#E2D9CC', radius: 12 })
            .borderRadius(12)
            .alignItems(HorizontalAlign.Start)
          }
        }
        .width('100%')
        .alignItems(VerticalAlign.Top)
      }

      // 6. Editorial Footer Stamp
      Row() {
        Row({ space: 8 }) {
          Image($r('app.media.app_icon'))
            .width(24)
            .height(24)
            .borderRadius(6)
            .clip(true)
          Column({ space: 1 }) {
            Text('拾物记')
              .fontSize(11.5)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.pt().text1)
            Text('拾起生活里值得留下的物')
              .fontSize(9.5)
              .fontColor(this.pt().text3)
          }
          .alignItems(HorizontalAlign.Start)
        }
        .alignItems(VerticalAlign.Center)

        Text('纯离线 · 鸿蒙原生')
          .fontSize(9)
          .fontWeight(FontWeight.Bold)
          .letterSpacing(0.8)
          .fontColor(this.pt().brand)
          .padding({ left: 8, right: 8, top: 3, bottom: 3 })
          .border({ width: 1.2, color: this.pt().brand, radius: 6 })
          .borderRadius(6)
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
      .alignItems(VerticalAlign.Center)
      .padding({ top: 10 })
      .border({ width: { top: 1.5 }, color: this.posterDark ? '#3A342E' : '#231F1B' })
    }
    .id(POSTER_NODE_ID)
    .width('100%')
    .padding(18)
    .backgroundColor(this.posterDark ? '#171513' : '#FAF6F0')
    .borderRadius(20)
    .border({ width: 1, color: this.posterDark ? '#35302B' : '#DFD5C7', radius: 20 })
  }

  build() {
    Column() {
      // Sheet Header + Quick Poster Toggles
      Column({ space: 10 }) {
        Text('生成拾物年鉴海报')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.t.text1)
          .width('100%')

        Row() {
          Row({ space: 2 }) {
            Text('奶油纸感')
              .fontSize(12)
              .fontWeight(!this.posterDark ? FontWeight.Medium : FontWeight.Regular)
              .fontColor(!this.posterDark ? this.t.text1 : this.t.text2)
              .backgroundColor(!this.posterDark ? this.t.surface : Color.Transparent)
              .borderRadius(8)
              .padding({ left: 10, right: 10, top: 5, bottom: 5 })
              .onClick(() => { this.posterDark = false; })
            Text('黑金可可')
              .fontSize(12)
              .fontWeight(this.posterDark ? FontWeight.Medium : FontWeight.Regular)
              .fontColor(this.posterDark ? this.t.text1 : this.t.text2)
              .backgroundColor(this.posterDark ? this.t.surface : Color.Transparent)
              .borderRadius(8)
              .padding({ left: 10, right: 10, top: 5, bottom: 5 })
              .onClick(() => { this.posterDark = true; })
          }
          .padding(3)
          .backgroundColor(this.t.subtle)
          .borderRadius(10)

          Text(this.hidePrices ? '✓ 已隐藏金额' : '隐藏金额')
            .fontSize(12)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.hidePrices ? this.t.brandOnSolid : this.t.text2)
            .backgroundColor(this.hidePrices ? this.t.brand : this.t.subtle)
            .borderRadius(10)
            .padding({ left: 12, right: 12, top: 7, bottom: 7 })
            .onClick(() => { this.hidePrices = !this.hidePrices; })
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)
        .alignItems(VerticalAlign.Center)
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 4, bottom: 10 })

      // Scrollable Full Poster Preview
      Scroll() {
        Column() {
          this.buildPosterCanvas()
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 4, bottom: 20 })
      }
      .align(Alignment.Top)
      .width('100%')
      .layoutWeight(1)
      .scrollBar(BarState.Off)

      // Sticky Zero-Permission SaveButton Footer
      Column() {
        SaveButton({
          icon: SaveIconStyle.FULL_FILLED,
          text: SaveDescription.SAVE_IMAGE,
          buttonType: ButtonType.Normal
        })
          .width('100%')
          .height(46)
          .borderRadius(12)
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.t.brandOnSolid)
          .iconColor(this.t.brandOnSolid)
          .backgroundColor(this.t.brand)
          .onClick((_event: ClickEvent, result: SaveButtonOnClickResult) => {
            if (result === SaveButtonOnClickResult.SUCCESS) {
              this.captureAndSave();
            } else {
              this.onErrorToast('未获得保存授权，请重试');
            }
          })
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 10, bottom: Math.max(16, this.bottomAvoidVp + 10) })
      .backgroundColor(this.t.surface)
      .border({ width: { top: 1 }, color: this.t.subtle })
    }
    .width('100%')
    .height('100%')
  }
}
