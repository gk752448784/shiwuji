import {
  calcItemStats,
  calcRetirePreviewSummary,
  formatDate,
  formatIntMoney,
  formatMoney,
  FreshLog,
  FreshRecord,
  ItemRecord,
  parseDateStr,
  RETIRE_REASONS,
  todayStr
} from '../model/Models';
import { ThemeTokens } from '../theme/Theme';

@Component
export struct RetireItemSheet {
  @Prop t: ThemeTokens;
  @Prop bottomAvoidVp: number;
  @Prop item: ItemRecord;
  onConfirmRetire: (id: number, retireDate: string, reason: string, resale: number) => void = () => {};

  @State retireDatePick: string = todayStr();
  @State retireReasonPick: string = '用坏了';
  @State retireResaleText: string = '';

  private openDatePicker(): void {
    this.getUIContext().showDatePickerDialog({
      start: new Date('1990-01-01'),
      end: new Date('2050-12-31'),
      selected: parseDateStr(this.retireDatePick),
      onDateAccept: (value: Date) => {
        this.retireDatePick = formatDate(value);
      }
    });
  }

  build() {
    Scroll() {
      Column({ space: 14 }) {
        Column({ space: 6 }) {
          Text(`送别「${this.item.name}」`)
            .fontSize(18)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.t.text1)
            .width('100%')
            .padding({ right: 36 })

          Row({ space: 6 }) {
            Text(this.item.cat)
              .fontSize(11).fontColor(this.t.text2).backgroundColor(this.t.subtle)
              .padding({ left: 8, right: 8, top: 3, bottom: 3 }).borderRadius(6)
            if (this.item.season.length > 0) {
              Text(this.item.season)
                .fontSize(11).fontColor(this.t.text2).backgroundColor(this.t.subtle)
                .padding({ left: 8, right: 8, top: 3, bottom: 3 }).borderRadius(6)
            }
            if (this.item.location.length > 0) {
              Text(this.item.location)
                .fontSize(11).fontColor(this.t.text2).backgroundColor(this.t.subtle)
                .padding({ left: 8, right: 8, top: 3, bottom: 3 }).borderRadius(6)
            }
            if (this.item.price > 0) {
              Text(`购入 ¥${formatIntMoney(this.item.price)}`)
                .fontSize(11).fontColor(this.t.brandInk).backgroundColor(this.t.brandSoft)
                .padding({ left: 8, right: 8, top: 3, bottom: 3 }).borderRadius(6)
            }
          }
          .width('100%')
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)

        if (this.item.photoPath.length > 0) {
          Column() {
            Image(this.item.photoPath)
              .width('100%')
              .height(200)
              .objectFit(ImageFit.Contain)
          }
          .width('100%')
          .backgroundColor(this.t.subtle)
          .borderRadius(14)
          .clip(true)
        }

        Row({ space: 8 }) {
          Column({ space: 4 }) {
            Text('购入日期').fontSize(11).fontColor(this.t.text3)
            Text(this.item.buyDate).fontSize(13).fontWeight(FontWeight.Medium).fontColor(this.t.text1)
          }
          .layoutWeight(1).padding(10).backgroundColor(this.t.subtle).borderRadius(12)

          Column({ space: 4 }) {
            Text('已陪伴').fontSize(11).fontColor(this.t.text3)
            Text(`${calcItemStats(this.item).days} 天`).fontSize(13).fontWeight(FontWeight.Medium).fontColor(this.t.text1)
          }
          .layoutWeight(1).padding(10).backgroundColor(this.t.subtle).borderRadius(12)

          Column({ space: 4 }) {
            Text('日均成本').fontSize(11).fontColor(this.t.brandInk)
            Text(calcItemStats(this.item).hasPrice ? `¥${formatMoney(calcItemStats(this.item).daily)}` : '未记价')
              .fontSize(13.5).fontWeight(FontWeight.Bold).fontColor(this.t.brandInk)
          }
          .layoutWeight(1).padding(10).backgroundColor(this.t.brandSoft)
          .border({ width: 1, color: this.t.isDark ? '#543A2C' : '#E8CFC0', radius: 12 })
          .borderRadius(12)
        }
        .width('100%')

        Column({ space: 10 }) {
          Row() {
            Text('送别日期').fontSize(12.5).fontWeight(FontWeight.Medium).fontColor(this.t.text2)
            Text(calcRetirePreviewSummary(this.item.buyDate, String(this.item.price), this.retireDatePick, this.retireReasonPick, this.retireResaleText))
              .fontSize(11.5).fontWeight(FontWeight.Medium).fontColor(this.t.brandInk)
          }
          .width('100%').justifyContent(FlexAlign.SpaceBetween)

          Row() {
            Text(this.retireDatePick).fontSize(14).fontColor(this.t.text1)
          }
          .width('100%').height(40).padding({ left: 12, right: 12 })
          .backgroundColor(this.t.surface).borderRadius(10)
          .onClick(() => { this.openDatePicker(); })

          Text('送别原因').fontSize(12.5).fontWeight(FontWeight.Medium).fontColor(this.t.text2)

          Row({ space: 8 }) {
            ForEach(RETIRE_REASONS, (rs: string) => {
              Text(rs)
                .fontSize(12).fontWeight(FontWeight.Medium)
                .fontColor(this.retireReasonPick === rs ? this.t.brandOnSolid : this.t.text2)
                .backgroundColor(this.retireReasonPick === rs ? this.t.brand : this.t.surface)
                .border({ width: 1, color: this.retireReasonPick === rs ? this.t.brand : this.t.hairline, radius: 16 })
                .borderRadius(16).padding({ left: 12, right: 12, top: 6, bottom: 6 })
                .onClick(() => { this.retireReasonPick = rs; })
            }, (rs: string) => `${rs}_${this.retireReasonPick === rs}`)
          }

          if (this.retireReasonPick === '出闲置') {
            TextInput({ text: this.retireResaleText, placeholder: '回血金额（选填）' })
              .type(InputType.NUMBER_DECIMAL).height(40).fontSize(14)
              .fontColor(this.t.text1).backgroundColor(this.t.surface).borderRadius(10)
              .onChange((val: string) => { this.retireResaleText = val; })
          }

          Button('确认送别')
            .width('100%').height(44).borderRadius(12)
            .fontSize(14).fontWeight(FontWeight.Medium)
            .fontColor(this.t.brandOnSolid).backgroundColor(this.t.brand)
            .margin({ top: 4 })
            .onClick(() => {
              const parsed = parseFloat(this.retireResaleText);
              const resale = this.retireReasonPick === '出闲置' && Number.isFinite(parsed) && parsed > 0 ? parsed : 0;
              this.onConfirmRetire(this.item.id, this.retireDatePick, this.retireReasonPick, resale);
            })
        }
        .width('100%').padding(14).backgroundColor(this.t.subtle).borderRadius(14).alignItems(HorizontalAlign.Start)
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 8, bottom: this.bottomAvoidVp + 36 })
    }
    .align(Alignment.Top)
    .width('100%')
    .layoutWeight(1)
    .scrollBar(BarState.Off)
  }
}

@Component
export struct FreshDetailSheet {
  @Prop t: ThemeTokens;
  @Prop bottomAvoidVp: number;
  @Prop fresh: FreshRecord;
  @Prop dataRev: number;
  onEdit: (f: FreshRecord) => void = () => {};
  onConsume: (id: number, delta: number) => void = () => {};
  onConsumeAll: (id: number) => void = () => {};
  onRestore: (id: number) => void = () => {};
  onDelete: (id: number) => void = () => {};

  build() {
    Scroll() {
      Column({ space: 14 }) {
        Row({ space: 10 }) {
          Text(this.fresh.name)
            .fontSize(18).fontWeight(FontWeight.Medium).fontColor(this.t.text1).layoutWeight(1)
          Text('编辑')
            .fontSize(12).fontWeight(FontWeight.Medium).fontColor(this.t.brandInk)
            .backgroundColor(this.t.brandSoft).padding({ left: 10, right: 10, top: 5, bottom: 5 })
            .borderRadius(8).margin({ right: 36 })
            .onClick(() => { this.onEdit(this.fresh); })
        }
        .width('100%')

        Row({ space: 8 }) {
          Column({ space: 4 }) {
            Text('到期日期').fontSize(11).fontColor(this.t.text3)
            Text(this.fresh.expireDate).fontSize(13).fontWeight(FontWeight.Medium).fontColor(this.t.text1)
          }
          .layoutWeight(1).padding(10).backgroundColor(this.t.subtle).borderRadius(12)

          Column({ space: 4 }) {
            Text('当前余量').fontSize(11).fontColor(this.t.text3)
            Text(`${this.fresh.qty} ${this.fresh.unit}`).fontSize(13).fontWeight(FontWeight.Medium).fontColor(this.t.text1)
          }
          .layoutWeight(1).padding(10).backgroundColor(this.t.subtle).borderRadius(12)

          Column({ space: 4 }) {
            Text('存放位置').fontSize(11).fontColor(this.t.text3)
            Text(this.fresh.location.length > 0 ? this.fresh.location : '未填写')
              .fontSize(13).fontWeight(FontWeight.Medium).fontColor(this.t.text1)
          }
          .layoutWeight(1).padding(10).backgroundColor(this.t.subtle).borderRadius(12)
        }
        .width('100%')

        if (this.fresh.status === 'done') {
          Button('再来一件（恢复库存）')
            .width('100%').height(44).borderRadius(12).fontSize(14)
            .fontColor(this.t.brandOnSolid).backgroundColor(this.t.brand)
            .onClick(() => { this.onRestore(this.fresh.id); })
        } else if (this.fresh.qty <= 1) {
          Row({ space: 10 }) {
            Button('标记已用完')
              .layoutWeight(1).height(44).borderRadius(12).fontSize(14)
              .fontColor(this.t.brandOnSolid).backgroundColor(this.t.brand)
              .onClick(() => { this.onConsume(this.fresh.id, -1); })
            Button(`+ 补货 1 ${this.fresh.unit}`)
              .layoutWeight(1).height(44).borderRadius(12).fontSize(14)
              .fontColor(this.t.text1).backgroundColor(this.t.subtle)
              .onClick(() => { this.onConsume(this.fresh.id, 1); })
          }
          .width('100%')
        } else {
          Column({ space: 8 }) {
            Row({ space: 10 }) {
              Button(`− 拿走 1 ${this.fresh.unit}`)
                .layoutWeight(1).height(44).borderRadius(12).fontSize(14)
                .fontColor(this.t.brandOnSolid).backgroundColor(this.t.brand)
                .onClick(() => { this.onConsume(this.fresh.id, -1); })
              Button(`+ 放回 1 ${this.fresh.unit}`)
                .layoutWeight(1).height(44).borderRadius(12).fontSize(14)
                .fontColor(this.t.text1).backgroundColor(this.t.subtle)
                .onClick(() => { this.onConsume(this.fresh.id, 1); })
            }
            .width('100%')

            Button('全部标记已用完')
              .width('100%').height(38).borderRadius(10).fontSize(13)
              .fontColor(this.t.text2).backgroundColor(this.t.subtle)
              .onClick(() => { this.onConsumeAll(this.fresh.id); })
          }
          .width('100%')
        }

        if (this.fresh.logs.length > 0) {
          Column({ space: 6 }) {
            Text('近期取用记录').fontSize(12).fontColor(this.t.text2)
            ForEach(this.fresh.logs, (lg: FreshLog) => {
              Row() {
                Text(lg.text).fontSize(13).fontColor(this.t.text1)
                Text(lg.time).fontSize(12).fontColor(this.t.text3)
              }
              .width('100%').justifyContent(FlexAlign.SpaceBetween).padding({ top: 4, bottom: 4 })
            }, (lg: FreshLog, idx: number) => `${idx}_${lg.time}_${this.dataRev}`)
          }
          .width('100%').padding(12).backgroundColor(this.t.subtle).borderRadius(12).alignItems(HorizontalAlign.Start)
        }

        Button('删除记录')
          .width('100%').height(42).borderRadius(10).fontSize(14)
          .fontColor(this.t.dangerInk).backgroundColor(this.t.dangerSoft)
          .onClick(() => { this.onDelete(this.fresh.id); })
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 8, bottom: this.bottomAvoidVp + 36 })
    }
    .align(Alignment.Top)
    .width('100%')
    .layoutWeight(1)
    .scrollBar(BarState.Off)
  }
}
