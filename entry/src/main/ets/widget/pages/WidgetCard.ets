interface WidgetRow {
  kind?: string;
  id?: number;
  name: string;
  tag: string;
  level: string;
}

const widgetStorage = new LocalStorage();

@Entry(widgetStorage)
@Component
struct WidgetCard {
  @LocalStorageProp('totalDailyText') totalDailyText: string = '¥0.00';
  @LocalStorageProp('subMonthlyText') subMonthlyText: string = '月订阅 ¥0';
  @LocalStorageProp('topAlertText') topAlertText: string = '近期一切新鲜';
  @LocalStorageProp('topAlertLevel') topAlertLevel: string = 'fresh';
  @LocalStorageProp('topAlertKind') topAlertKind: string = '';
  @LocalStorageProp('topAlertId') topAlertId: number = -1;
  @LocalStorageProp('rows') rows: WidgetRow[] = [];
  @LocalStorageProp('hasData') hasData: boolean = false;
  @LocalStorageProp('isWide') isWide: boolean = false;
  @LocalStorageProp('avatarId') avatarId: string = 'cat';

  private avatarRes(): Resource {
    switch (this.avatarId) {
      case 'dog': return $r('app.media.avatar_dog');
      case 'bear': return $r('app.media.avatar_bear');
      case 'pig': return $r('app.media.avatar_pig');
      case 'tiger': return $r('app.media.avatar_tiger');
      case 'bunny': return $r('app.media.avatar_bunny');
      default: return $r('app.media.avatar_cat');
    }
  }

  private alertBg(level: string): Resource {
    if (level === 'danger') {
      return $r('app.color.widget_danger_bg');
    }
    if (level === 'warn') {
      return $r('app.color.widget_warn_bg');
    }
    return $r('app.color.widget_fresh_bg');
  }

  private alertInk(level: string): Resource {
    if (level === 'danger') {
      return $r('app.color.widget_danger_ink');
    }
    if (level === 'warn') {
      return $r('app.color.widget_warn_ink');
    }
    return $r('app.color.widget_fresh_ink');
  }

  private openApp(kind: string = '', id: number = -1): void {
    postCardAction(this, {
      action: 'router',
      abilityName: 'EntryAbility',
      params: { from: 'widget', kind, id }
    });
  }

  build() {
    Column() {
      if (this.isWide) {
        // 2x4 wide layout
        Row({ space: 12 }) {
          Column() {
            Row({ space: 6 }) {
              Image(this.avatarRes())
                .width(18)
                .height(18)
                .borderRadius(5)
              Text('拾物记')
                .fontSize(12)
                .fontWeight(FontWeight.Medium)
                .fontColor($r('app.color.widget_brand_ink'))
            }

            Column({ space: 2 }) {
              Text(this.totalDailyText)
                .fontSize(22)
                .minFontSize(12)
                .maxFontSize(22)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.widget_text_1'))
                .maxLines(1)
                .width('100%')
              Text('日均总花销')
                .fontSize(11)
                .fontColor($r('app.color.widget_text_2'))
            }
            .width('100%')
            .alignItems(HorizontalAlign.Start)

            Text(this.subMonthlyText)
              .fontSize(11)
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.widget_sub_ink'))
              .maxLines(1)
          }
          .width(118)
          .height('100%')
          .justifyContent(FlexAlign.SpaceBetween)
          .alignItems(HorizontalAlign.Start)
          .padding({ right: 8 })
          .border({ width: { right: 1 }, color: $r('app.color.widget_divider'), style: BorderStyle.Dashed })
          .onClick(() => { this.openApp(); })

          Column({ space: 8 }) {
            if (this.rows.length > 0) {
              ForEach(this.rows, (r: WidgetRow) => {
                Row({ space: 6 }) {
                  Row({ space: 6 }) {
                    Column()
                      .width(6)
                      .height(6)
                      .borderRadius(3)
                      .backgroundColor(this.alertInk(r.level))
                    Text(r.name)
                      .fontSize(12)
                      .fontColor($r('app.color.widget_text_1'))
                      .maxLines(1)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                      .layoutWeight(1)
                  }
                  .layoutWeight(1)

                  Text(r.tag)
                    .fontSize(10)
                    .fontWeight(FontWeight.Medium)
                    .fontColor(this.alertInk(r.level))
                    .backgroundColor(this.alertBg(r.level))
                    .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                    .borderRadius(6)
                }
                .width('100%')
                .alignItems(VerticalAlign.Center)
                .onClick(() => { this.openApp(r.kind, r.id); })
              }, (r: WidgetRow, idx: number) => `${idx}_${r.name}`)
            } else {
              Text(this.hasData ? '未来 14 天无临期' : '点击记下第一笔')
                .fontSize(12)
                .fontColor($r('app.color.widget_text_2'))
                .onClick(() => { this.openApp(); })
            }
          }
          .layoutWeight(1)
          .height('100%')
          .justifyContent(FlexAlign.Center)
        }
        .width('100%')
        .height('100%')
      } else {
        // 2x2 square layout
        Column() {
          Row({ space: 6 }) {
            Image(this.avatarRes())
              .width(18)
              .height(18)
              .borderRadius(5)
            Text('拾物记')
              .fontSize(12)
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.widget_brand_ink'))
          }

          Column({ space: 2 }) {
            Text(this.totalDailyText)
              .fontSize(24)
              .minFontSize(14)
              .maxFontSize(24)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.widget_text_1'))
              .maxLines(1)
              .width('100%')
            Text('今日日均总成本')
              .fontSize(11)
              .fontColor($r('app.color.widget_text_2'))
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)

          Text(this.hasData ? this.topAlertText : '点击开始记录')
            .fontSize(11)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.alertInk(this.topAlertLevel))
            .backgroundColor(this.alertBg(this.topAlertLevel))
            .padding({ left: 8, right: 8, top: 4, bottom: 4 })
            .borderRadius(6)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .width('100%')
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.SpaceBetween)
        .alignItems(HorizontalAlign.Start)
        .onClick(() => { this.openApp(this.topAlertKind, this.topAlertId); })
      }
    }
    .width('100%')
    .height('100%')
    .padding(14)
    .backgroundColor($r('app.color.widget_bg'))
  }
}
