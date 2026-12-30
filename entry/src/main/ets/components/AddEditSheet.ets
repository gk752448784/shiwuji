import { common } from '@kit.AbilityKit';
import {
  addBillingMonths,
  addDaysToStr,
  autoMatchIcon,
  calcRetirePreviewSummary,
  canAdvanceSubscriptionDays,
  formatDate,
  FRESH_CATS,
  FRESH_ICONS,
  FreshRecord,
  getIconResource,
  ICON_GROUPS,
  IconGroup,
  IconItem,
  isValidDateStr,
  ITEM_EDIT_CATS,
  ITEM_ICONS,
  ItemRecord,
  parseDateStr,
  RETIRE_REASONS,
  SEASONS,
  SUB_CATS,
  SUB_ICONS,
  SubCycle,
  SubRecord,
  todayStr
} from '../model/Models';
import { ThemeTokens } from '../theme/Theme';
import {
  cutoutPhotoToSandbox,
  discardGeneratedPhoto,
  isCutoutPhoto,
  pickPhotoToSandbox,
  takePhotoToSandbox
} from '../utils/MediaHelper';
import { stageGradientColors } from './Cards';

export type AddMode = 'item' | 'sub' | 'fresh';

@Component
export struct AddEditSheet {
  @Prop t: ThemeTokens;
  @Prop bottomAvoidVp: number;
  @Prop dataBusy: boolean;
  editingId: number = -1;
  initialMode: AddMode = 'item';
  editingItem?: ItemRecord = undefined;
  editingSub?: SubRecord = undefined;
  editingFresh?: FreshRecord = undefined;

  onSaveItem: (rec: ItemRecord, isEdit: boolean) => Promise<boolean> = async () => false;
  onSaveSub: (rec: SubRecord, isEdit: boolean) => Promise<boolean> = async () => false;
  onSaveFresh: (rec: FreshRecord, isEdit: boolean) => Promise<boolean> = async () => false;
  onToast: (msg: string) => void = () => {};
  onErrorToast: (msg: string) => void = () => {};

  @State addMode: AddMode = 'item';
  @State showIconPicker: boolean = false;
  @State iconPickerGroupId: string = 'tech';
  @State photoRevision: number = 0;
  @State cutoutRevision: number = -1;
  @State formIcon: string = 'coat';
  @State formPhotoPath: string = '';
  @State formName: string = '';
  @State formPrice: string = '';
  @State formDate: string = todayStr();
  @State formCat: string = '衣物';
  @State formSeason: string = '四季';
  @State formLocation: string = '';
  @State formCycle: SubCycle = 'month';
  @State formCustomDays: string = '30';
  @State formQty: string = '1';
  @State formUnit: string = '件';
  @State retireDatePick: string = todayStr();
  @State retireReasonPick: string = '用坏了';
  @State retireResaleText: string = '';
  @State editingItemRetired: boolean = false;

  private draftPhotoPath: string = '';
  private alive: boolean = true;

  private getCtx(): common.UIAbilityContext {
    return this.getUIContext().getHostContext() as common.UIAbilityContext;
  }

  aboutToAppear(): void {
    this.alive = true;
    if (this.editingId >= 0 && this.initialMode === 'item' && this.editingItem) {
      const it = this.editingItem;
      this.addMode = 'item';
      this.formIcon = it.icon;
      this.formPhotoPath = it.photoPath;
      this.formName = it.name;
      this.formPrice = it.price > 0 ? String(it.price) : '';
      this.formDate = it.buyDate;
      this.formCat = it.cat;
      this.formSeason = it.season.length > 0 ? it.season : '四季';
      this.formLocation = it.location;
      this.editingItemRetired = it.status === 'retired';
      this.retireDatePick = it.retireDate.length > 0 ? it.retireDate : todayStr();
      this.retireReasonPick = it.retireReason.length > 0 ? it.retireReason : '用坏了';
      this.retireResaleText = it.resale > 0 ? String(it.resale) : '';
    } else if (this.editingId >= 0 && this.initialMode === 'sub' && this.editingSub) {
      const s = this.editingSub;
      this.addMode = 'sub';
      this.formIcon = s.icon;
      this.formPhotoPath = '';
      this.formName = s.name;
      this.formPrice = String(s.price);
      this.formDate = s.nextDate;
      this.formCat = s.cat;
      this.formCycle = s.cycle;
      this.formCustomDays = String(s.customDays);
    } else if (this.editingId >= 0 && this.initialMode === 'fresh' && this.editingFresh) {
      const f = this.editingFresh;
      this.addMode = 'fresh';
      this.formIcon = f.icon;
      this.formPhotoPath = '';
      this.formName = f.name;
      this.formDate = f.expireDate;
      this.formCat = f.cat;
      this.formLocation = f.location;
      this.formQty = String(f.qty);
      this.formUnit = f.unit;
    } else {
      this.resetForm(this.initialMode);
    }
  }

  aboutToDisappear(): void {
    this.alive = false;
    this.photoRevision++;
    this.discardDraftPhoto();
  }

  private discardDraftPhoto(): void {
    const draft = this.draftPhotoPath;
    this.draftPhotoPath = '';
    if (draft.length > 0) {
      discardGeneratedPhoto(this.getCtx(), draft);
    }
  }

  private setFormPhoto(uri: string, isDraft: boolean = false): void {
    this.photoRevision++;
    if (this.draftPhotoPath !== uri) {
      this.discardDraftPhoto();
    }
    this.draftPhotoPath = isDraft ? uri : '';
    this.formPhotoPath = uri;
  }

  private resetForm(mode: AddMode): void {
    this.addMode = mode;
    this.formName = '';
    this.formPrice = '';
    this.setFormPhoto('');
    this.formLocation = '';
    this.formSeason = '四季';
    this.formCycle = 'month';
    this.formCustomDays = '30';
    this.formQty = '1';
    this.formUnit = mode === 'fresh' ? '瓶' : '件';
    this.editingItemRetired = false;
    if (mode === 'item') {
      this.formIcon = 'coat';
      this.formCat = '衣物';
      this.formDate = todayStr();
    } else if (mode === 'sub') {
      this.formIcon = 'cloud';
      this.formCat = '云盘';
      this.formDate = addBillingMonths(todayStr(), 1);
    } else {
      this.formIcon = 'milk';
      this.formCat = '食品';
      this.formDate = addDaysToStr(todayStr(), 14);
    }
  }

  private openDatePicker(current: string, onPicked: (val: string) => void): void {
    this.getUIContext().showDatePickerDialog({
      start: new Date('1990-01-01'),
      end: new Date('2050-12-31'),
      selected: parseDateStr(current),
      onDateAccept: (value: Date) => {
        onPicked(formatDate(value));
      }
    });
  }

  private quickIcons(): string[] {
    const base = this.addMode === 'item' ? ITEM_ICONS : (this.addMode === 'sub' ? SUB_ICONS : FRESH_ICONS);
    if (this.formIcon.length > 0 && base.indexOf(this.formIcon) < 0) {
      return [this.formIcon].concat(base);
    }
    return base;
  }

  private activeGroupIcons(): IconItem[] {
    for (let i = 0; i < ICON_GROUPS.length; i++) {
      if (ICON_GROUPS[i].id === this.iconPickerGroupId) {
        return ICON_GROUPS[i].icons;
      }
    }
    return ICON_GROUPS[0].icons;
  }

  private async handleSelectPhoto(takePhoto: boolean): Promise<void> {
    const context = this.getCtx();
    const revision = ++this.photoRevision;
    let uri = '';
    try {
      uri = takePhoto ? await takePhotoToSandbox(context) : await pickPhotoToSandbox(context);
    } catch (_e) {
      if (revision === this.photoRevision && this.alive) {
        this.onErrorToast('无法保存照片，请重试');
      }
      return;
    }
    if (uri.length === 0) {
      return;
    }
    if (revision !== this.photoRevision || !this.alive || this.dataBusy) {
      discardGeneratedPhoto(context, uri);
      return;
    }
    this.setFormPhoto(uri, true);
  }

  private async handleCutoutPhoto(): Promise<void> {
    if (this.cutoutRevision >= 0 || this.formPhotoPath.length === 0 || isCutoutPhoto(this.formPhotoPath)) {
      return;
    }
    const context = this.getCtx();
    const revision = this.photoRevision;
    this.cutoutRevision = revision;
    let cutUri = '';
    let saveFailed = false;
    try {
      cutUri = await cutoutPhotoToSandbox(context, this.formPhotoPath);
    } catch (_e) {
      saveFailed = true;
    } finally {
      this.cutoutRevision = -1;
    }
    if (revision !== this.photoRevision || !this.alive) {
      discardGeneratedPhoto(context, cutUri);
      return;
    }
    if (saveFailed) {
      this.onErrorToast('无法保存抠图结果，请重试');
    } else if (cutUri.length > 0) {
      this.setFormPhoto(cutUri, true);
      this.onToast('已抠出透明底展柜图');
    } else {
      this.onToast('未识别到清晰主体，已保留原图');
    }
  }

  private async handleSave(): Promise<void> {
    if (this.dataBusy || this.cutoutRevision === this.photoRevision) {
      return;
    }
    const name = this.formName.trim();
    if (name.length === 0) {
      this.onToast('请先填写名称');
      return;
    }
    const isEdit = this.editingId >= 0;
    const nowId = isEdit ? this.editingId : Date.now();

    if (this.addMode === 'item') {
      const priceVal = parseFloat(this.formPrice);
      const safePrice = (Number.isFinite(priceVal) && priceVal > 0) ? priceVal : 0;
      const existing = this.editingItem;
      const isRetiredEdit = existing !== undefined && existing.status === 'retired';
      const resaleVal = parseFloat(this.retireResaleText);
      const safeResale = (Number.isFinite(resaleVal) && resaleVal > 0) ? resaleVal : 0;
      const rec: ItemRecord = {
        id: nowId,
        name,
        cat: this.formCat,
        season: this.formCat === '衣物' ? this.formSeason : '',
        location: this.formLocation.trim(),
        icon: this.formIcon,
        photoPath: this.formPhotoPath,
        price: safePrice,
        buyDate: this.formDate,
        status: existing ? existing.status : 'active',
        retireDate: isRetiredEdit ? this.retireDatePick : (existing ? existing.retireDate : ''),
        resale: isRetiredEdit ? (this.retireReasonPick === '出闲置' ? safeResale : 0) : (existing ? existing.resale : 0),
        retireReason: isRetiredEdit ? this.retireReasonPick : (existing ? existing.retireReason : '')
      };
      const ok = await this.onSaveItem(rec, isEdit);
      if (ok && this.draftPhotoPath === rec.photoPath) {
        this.draftPhotoPath = '';
      }
    } else if (this.addMode === 'sub') {
      const priceVal = parseFloat(this.formPrice);
      if (!Number.isFinite(priceVal) || priceVal <= 0) {
        this.onToast('请填写订阅金额');
        return;
      }
      const cDays = Number(this.formCustomDays.trim());
      const renewalBase = this.formDate < todayStr() ? todayStr() : this.formDate;
      if (!isValidDateStr(this.formDate)) {
        this.onErrorToast('请选择有效的扣费日期');
        return;
      }
      if (this.formCycle === 'custom' &&
        (!/^\d+$/.test(this.formCustomDays.trim()) || !canAdvanceSubscriptionDays(renewalBase, cDays))) {
        this.onErrorToast('请输入有效的周期天数');
        return;
      }
      const existingS = this.editingSub;
      const rec: SubRecord = {
        id: nowId,
        name,
        cat: this.formCat,
        icon: this.formIcon,
        price: priceVal,
        cycle: this.formCycle,
        customDays: Number.isSafeInteger(cDays) && cDays > 0 ? cDays : 30,
        nextDate: this.formDate,
        billingDay: existingS && existingS.nextDate === this.formDate && existingS.cycle === this.formCycle
          ? existingS.billingDay : undefined,
        status: existingS ? existingS.status : 'active'
      };
      await this.onSaveSub(rec, isEdit);
    } else {
      const existingF = this.editingFresh;
      const qVal = parseInt(this.formQty, 10);
      const safeQty = Number.isSafeInteger(qVal) && (qVal > 0 || (existingF !== undefined && qVal === 0))
        ? qVal : (existingF ? existingF.qty : 1);
      const unitStr = this.formUnit.trim().length > 0 ? this.formUnit.trim() : '件';
      const rec: FreshRecord = {
        id: nowId,
        name,
        cat: this.formCat,
        location: this.formLocation.trim(),
        icon: this.formIcon,
        expireDate: this.formDate,
        qty: safeQty,
        initQty: existingF ? Math.max(existingF.initQty, safeQty) : safeQty,
        unit: unitStr,
        status: safeQty === 0 ? 'done' : 'active',
        logs: existingF ? existingF.logs : []
      };
      await this.onSaveFresh(rec, isEdit);
    }
  }

  build() {
    Column() {
      Scroll() {
        Column({ space: 14 }) {
          Text(this.editingId >= 0 ? '编辑记录' : '记一笔')
            .fontSize(18)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.t.text1)
            .width('100%')

          if (this.editingId < 0) {
            Row({ space: 4 }) {
              Text('好物')
                .layoutWeight(1).height(32).textAlign(TextAlign.Center).fontSize(13).fontWeight(FontWeight.Medium)
                .fontColor(this.addMode === 'item' ? this.t.text1 : this.t.text2)
                .backgroundColor(this.addMode === 'item' ? this.t.surface : Color.Transparent)
                .borderRadius(8)
                .onClick(() => { this.resetForm('item'); })
              Text('订阅')
                .layoutWeight(1).height(32).textAlign(TextAlign.Center).fontSize(13).fontWeight(FontWeight.Medium)
                .fontColor(this.addMode === 'sub' ? this.t.text1 : this.t.text2)
                .backgroundColor(this.addMode === 'sub' ? this.t.surface : Color.Transparent)
                .borderRadius(8)
                .onClick(() => { this.resetForm('sub'); })
              Text('保鲜')
                .layoutWeight(1).height(32).textAlign(TextAlign.Center).fontSize(13).fontWeight(FontWeight.Medium)
                .fontColor(this.addMode === 'fresh' ? this.t.text1 : this.t.text2)
                .backgroundColor(this.addMode === 'fresh' ? this.t.surface : Color.Transparent)
                .borderRadius(8)
                .onClick(() => { this.resetForm('fresh'); })
            }
            .width('100%')
            .padding(4)
            .backgroundColor(this.t.subtle)
            .borderRadius(12)
          }

          if (this.addMode === 'item') {
            Row({ space: 8 }) {
              Button('拍照记录')
                .layoutWeight(1).height(38).fontSize(13)
                .fontColor(this.t.brandInk).backgroundColor(this.t.brandSoft).borderRadius(10)
                .onClick(() => { this.handleSelectPhoto(true); })
              Button('从相册选图')
                .layoutWeight(1).height(38).fontSize(13)
                .fontColor(this.t.text1).backgroundColor(this.t.subtle).borderRadius(10)
                .onClick(() => { this.handleSelectPhoto(false); })
            }
            .width('100%')

            if (this.formPhotoPath.length > 0) {
              Row({ space: 10 }) {
                Column() {
                  Image(this.formPhotoPath)
                    .width(56).height(56)
                    .padding(isCutoutPhoto(this.formPhotoPath) ? 4 : 0)
                    .objectFit(isCutoutPhoto(this.formPhotoPath) ? ImageFit.Contain : ImageFit.Cover)
                }
                .width(56).height(56).borderRadius(10)
                .linearGradient({ angle: 155, colors: stageGradientColors(this.t.isDark) })
                .clip(true).justifyContent(FlexAlign.Center)

                Text(isCutoutPhoto(this.formPhotoPath) ? '透明底展柜图（本机沙箱）' : '已选照片（可离线抠图）')
                  .fontSize(12).fontColor(this.t.text2).layoutWeight(1)
                  .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })

                if (!isCutoutPhoto(this.formPhotoPath)) {
                  Text(this.cutoutRevision === this.photoRevision ? '抠图中…' : '一键抠图')
                    .fontSize(11.5).fontWeight(FontWeight.Medium)
                    .fontColor(this.t.brandOnSolid).backgroundColor(this.t.brand)
                    .padding({ left: 10, right: 10, top: 5, bottom: 5 }).borderRadius(8)
                    .opacity(this.cutoutRevision === this.photoRevision ? 0.65 : 1)
                    .onClick(() => { this.handleCutoutPhoto(); })
                }

                Text('移除')
                  .fontSize(12).fontColor(this.t.dangerInk)
                  .onClick(() => { this.setFormPhoto(''); })
              }
              .width('100%').padding(8).backgroundColor(this.t.subtle).borderRadius(12)
              .alignItems(VerticalAlign.Center)
            }
          }

          // Quick icon strip + warm-apricot "更多 ▾"
          Row({ space: 8 }) {
            Scroll() {
              Row({ space: 8 }) {
                ForEach(this.quickIcons(), (ico: string) => {
                  Column() {
                    Image(getIconResource(ico))
                      .width(22).height(22)
                      .scale(this.formIcon === ico && this.formPhotoPath.length === 0 ? { x: 1.12, y: 1.12 } : { x: 1, y: 1 })
                      .animation({ duration: 160, curve: Curve.FastOutSlowIn })
                  }
                  .width(40).height(40).borderRadius(10)
                  .backgroundColor(this.formIcon === ico && this.formPhotoPath.length === 0 ? this.t.brandSoft : this.t.subtle)
                  .border({
                    width: 1.5,
                    color: this.formIcon === ico && this.formPhotoPath.length === 0 ? this.t.brand : Color.Transparent,
                    radius: 10
                  })
                  .justifyContent(FlexAlign.Center)
                  .onClick(() => {
                    this.formIcon = ico;
                    this.setFormPhoto('');
                  })
                }, (ico: string) => `${this.addMode}_${ico}_${this.formIcon === ico}_${this.formPhotoPath.length === 0}`)
              }
            }
            .scrollable(ScrollDirection.Horizontal).scrollBar(BarState.Off).align(Alignment.Start).layoutWeight(1)

            Text(this.showIconPicker ? '收起 ▴' : '更多 ▾')
              .fontSize(12).fontWeight(FontWeight.Medium)
              .fontColor(this.showIconPicker ? this.t.brandOnSolid : this.t.brandInk)
              .backgroundColor(this.showIconPicker ? this.t.brand : this.t.brandSoft)
              .borderRadius(10).height(40).padding({ left: 11, right: 11 }).textAlign(TextAlign.Center)
              .onClick(() => {
                if (!this.showIconPicker) {
                  this.iconPickerGroupId = this.addMode === 'sub' ? 'sub' : (this.addMode === 'fresh' ? 'fresh' : 'tech');
                }
                this.showIconPicker = !this.showIconPicker;
              })
          }
          .width('100%').alignItems(VerticalAlign.Center)

          if (this.showIconPicker) {
            Column({ space: 10 }) {
              Scroll() {
                Row({ space: 6 }) {
                  ForEach(ICON_GROUPS, (grp: IconGroup) => {
                    Text(grp.label)
                      .fontSize(11.5).fontWeight(FontWeight.Medium)
                      .fontColor(this.iconPickerGroupId === grp.id ? this.t.brandOnSolid : this.t.text2)
                      .backgroundColor(this.iconPickerGroupId === grp.id ? this.t.brand : this.t.surface)
                      .border({ width: 1, color: this.iconPickerGroupId === grp.id ? this.t.brand : this.t.hairline, radius: 14 })
                      .borderRadius(14).padding({ left: 10, right: 10, top: 5, bottom: 5 })
                      .onClick(() => { this.iconPickerGroupId = grp.id; })
                  }, (grp: IconGroup) => `ig_${grp.id}_${this.iconPickerGroupId === grp.id}`)
                }
              }
              .scrollable(ScrollDirection.Horizontal).scrollBar(BarState.Off).align(Alignment.Start).width('100%')

              Grid() {
                ForEach(this.activeGroupIcons(), (item: IconItem) => {
                  GridItem() {
                    Column({ space: 4 }) {
                      Image(getIconResource(item.key))
                        .width(22).height(22)
                        .scale(this.formIcon === item.key ? { x: 1.12, y: 1.12 } : { x: 1, y: 1 })
                        .animation({ duration: 160, curve: Curve.FastOutSlowIn })
                      Text(item.label)
                        .fontSize(10.5)
                        .fontColor(this.formIcon === item.key ? this.t.brandInk : this.t.text2)
                        .fontWeight(this.formIcon === item.key ? FontWeight.Medium : FontWeight.Regular)
                        .maxLines(1)
                    }
                    .width('100%').padding({ top: 9, bottom: 8, left: 4, right: 4 })
                    .backgroundColor(this.formIcon === item.key ? this.t.brandSoft : this.t.surface)
                    .border({ width: 1.5, color: this.formIcon === item.key ? this.t.brand : Color.Transparent, radius: 12 })
                    .borderRadius(12)
                    .onClick(() => {
                      this.formIcon = item.key;
                      this.setFormPhoto('');
                      this.showIconPicker = false;
                    })
                  }
                }, (item: IconItem) => `ic_${this.iconPickerGroupId}_${item.key}_${this.formIcon === item.key}`)
              }
              .columnsTemplate('1fr 1fr 1fr 1fr').columnsGap(8).rowsGap(8).width('100%')
            }
            .width('100%').padding(12).backgroundColor(this.t.subtle).borderRadius(14)
          }

          // Name
          Column({ space: 6 }) {
            Text('名称').fontSize(12).fontColor(this.t.text2)
            TextInput({
              text: this.formName,
              placeholder: this.addMode === 'item' ? '黑色风衣、机械键盘' : (this.addMode === 'sub' ? '华为云空间、AI 会员' : '鲜牛奶、防晒乳')
            })
              .height(42).fontSize(14).fontColor(this.t.text1).backgroundColor(this.t.subtle).borderRadius(10)
              .onChange((val: string) => {
                this.formName = val;
                if (this.editingId < 0) {
                  const matched = autoMatchIcon(val);
                  if (matched) {
                    this.formIcon = matched.icon;
                    if (this.addMode === 'item' && ITEM_EDIT_CATS.indexOf(matched.cat) >= 0) {
                      this.formCat = matched.cat;
                    } else if (this.addMode === 'sub' && SUB_CATS.indexOf(matched.cat) >= 0) {
                      this.formCat = matched.cat;
                    } else if (this.addMode === 'fresh' && FRESH_CATS.indexOf(matched.cat) >= 0) {
                      this.formCat = matched.cat;
                    }
                  }
                }
              })
          }
          .width('100%').alignItems(HorizontalAlign.Start)

          // Date + Price / Qty
          Row({ space: 10 }) {
            Column({ space: 6 }) {
              Text(this.addMode === 'item' ? '购入日期' : (this.addMode === 'sub' ? '下次扣费日' : '到期日期'))
                .fontSize(12).fontColor(this.t.text2)
              Row() {
                Text(this.formDate).fontSize(14).fontColor(this.t.text1)
              }
              .width('100%').height(42).padding({ left: 12, right: 12 })
              .backgroundColor(this.t.subtle).borderRadius(10)
              .onClick(() => { this.openDatePicker(this.formDate, (d: string) => { this.formDate = d; }); })
            }
            .layoutWeight(1).alignItems(HorizontalAlign.Start)

            if (this.addMode !== 'fresh') {
              Column({ space: 6 }) {
                Text(this.addMode === 'item' ? '价格（选填）' : '每期金额').fontSize(12).fontColor(this.t.text2)
                TextInput({ text: this.formPrice, placeholder: this.addMode === 'item' ? '忘了可留空' : '如 21' })
                  .type(InputType.NUMBER_DECIMAL).height(42).fontSize(14)
                  .fontColor(this.t.text1).backgroundColor(this.t.subtle).borderRadius(10)
                  .onChange((val: string) => { this.formPrice = val; })
              }
              .layoutWeight(1).alignItems(HorizontalAlign.Start)
            } else {
              Column({ space: 6 }) {
                Text('数量与单位').fontSize(12).fontColor(this.t.text2)
                Row({ space: 6 }) {
                  TextInput({ text: this.formQty, placeholder: '1' })
                    .type(InputType.Number).layoutWeight(1).height(42).fontSize(14)
                    .fontColor(this.t.text1).backgroundColor(this.t.subtle).borderRadius(10)
                    .onChange((val: string) => { this.formQty = val; })
                  TextInput({ text: this.formUnit, placeholder: '瓶' })
                    .width(64).height(42).fontSize(14)
                    .fontColor(this.t.text1).backgroundColor(this.t.subtle).borderRadius(10)
                    .onChange((val: string) => { this.formUnit = val; })
                }
              }
              .layoutWeight(1).alignItems(HorizontalAlign.Start)
            }
          }
          .width('100%')

          // Date quick-pick chips
          Scroll() {
            Row({ space: 6 }) {
              if (this.addMode === 'fresh') {
                ForEach([3, 7, 14, 30, 90], (d: number) => {
                  Text(`+${d}天`)
                    .fontSize(11.5).fontWeight(FontWeight.Medium)
                    .fontColor(this.formDate === addDaysToStr(todayStr(), d) ? this.t.freshInk : this.t.text2)
                    .backgroundColor(this.formDate === addDaysToStr(todayStr(), d) ? this.t.freshSoft : this.t.subtle)
                    .borderRadius(8).padding({ left: 10, right: 10, top: 5, bottom: 5 })
                    .onClick(() => { this.formDate = addDaysToStr(todayStr(), d); })
                }, (d: number) => `fd_${d}_${this.formDate === addDaysToStr(todayStr(), d)}`)
              } else if (this.addMode === 'item') {
                Text('今天').fontSize(11.5).fontWeight(FontWeight.Medium)
                  .fontColor(this.formDate === todayStr() ? this.t.brandInk : this.t.text2)
                  .backgroundColor(this.formDate === todayStr() ? this.t.brandSoft : this.t.subtle)
                  .borderRadius(8).padding({ left: 10, right: 10, top: 5, bottom: 5 })
                  .onClick(() => { this.formDate = todayStr(); })
                Text('昨天').fontSize(11.5).fontWeight(FontWeight.Medium)
                  .fontColor(this.formDate === addDaysToStr(todayStr(), -1) ? this.t.brandInk : this.t.text2)
                  .backgroundColor(this.formDate === addDaysToStr(todayStr(), -1) ? this.t.brandSoft : this.t.subtle)
                  .borderRadius(8).padding({ left: 10, right: 10, top: 5, bottom: 5 })
                  .onClick(() => { this.formDate = addDaysToStr(todayStr(), -1); })
                Text('前天').fontSize(11.5).fontWeight(FontWeight.Medium)
                  .fontColor(this.formDate === addDaysToStr(todayStr(), -2) ? this.t.brandInk : this.t.text2)
                  .backgroundColor(this.formDate === addDaysToStr(todayStr(), -2) ? this.t.brandSoft : this.t.subtle)
                  .borderRadius(8).padding({ left: 10, right: 10, top: 5, bottom: 5 })
                  .onClick(() => { this.formDate = addDaysToStr(todayStr(), -2); })
              } else {
                Text('+7天').fontSize(11.5).fontWeight(FontWeight.Medium)
                  .fontColor(this.formDate === addDaysToStr(todayStr(), 7) ? this.t.subInk : this.t.text2)
                  .backgroundColor(this.formDate === addDaysToStr(todayStr(), 7) ? this.t.subSoft : this.t.subtle)
                  .borderRadius(8).padding({ left: 10, right: 10, top: 5, bottom: 5 })
                  .onClick(() => { this.formDate = addDaysToStr(todayStr(), 7); })
                Text('+1月').fontSize(11.5).fontWeight(FontWeight.Medium)
                  .fontColor(this.formDate === addBillingMonths(todayStr(), 1) ? this.t.subInk : this.t.text2)
                  .backgroundColor(this.formDate === addBillingMonths(todayStr(), 1) ? this.t.subSoft : this.t.subtle)
                  .borderRadius(8).padding({ left: 10, right: 10, top: 5, bottom: 5 })
                  .onClick(() => { this.formDate = addBillingMonths(todayStr(), 1); })
                Text('+1季').fontSize(11.5).fontWeight(FontWeight.Medium)
                  .fontColor(this.formDate === addBillingMonths(todayStr(), 3) ? this.t.subInk : this.t.text2)
                  .backgroundColor(this.formDate === addBillingMonths(todayStr(), 3) ? this.t.subSoft : this.t.subtle)
                  .borderRadius(8).padding({ left: 10, right: 10, top: 5, bottom: 5 })
                  .onClick(() => { this.formDate = addBillingMonths(todayStr(), 3); })
                Text('+1年').fontSize(11.5).fontWeight(FontWeight.Medium)
                  .fontColor(this.formDate === addBillingMonths(todayStr(), 12) ? this.t.subInk : this.t.text2)
                  .backgroundColor(this.formDate === addBillingMonths(todayStr(), 12) ? this.t.subSoft : this.t.subtle)
                  .borderRadius(8).padding({ left: 10, right: 10, top: 5, bottom: 5 })
                  .onClick(() => { this.formDate = addBillingMonths(todayStr(), 12); })
              }
            }
          }
          .scrollable(ScrollDirection.Horizontal).scrollBar(BarState.Off).align(Alignment.Start)
          .width('100%').margin({ top: -6 })

          // Category pills
          Column({ space: 6 }) {
            Text('分类').fontSize(12).fontColor(this.t.text2)
            Scroll() {
              Row({ space: 8 }) {
                ForEach(this.addMode === 'item' ? ITEM_EDIT_CATS : (this.addMode === 'sub' ? SUB_CATS : FRESH_CATS), (c: string) => {
                  Text(c)
                    .fontSize(12).fontWeight(FontWeight.Medium)
                    .fontColor(this.formCat === c ? this.t.brandOnSolid : this.t.text2)
                    .backgroundColor(this.formCat === c ? this.t.brand : this.t.surface)
                    .border({ width: 1, color: this.formCat === c ? this.t.brand : this.t.hairline, radius: 16 })
                    .borderRadius(16).padding({ left: 12, right: 12, top: 6, bottom: 6 })
                    .onClick(() => { this.formCat = c; })
                }, (c: string) => `${this.addMode}_${c}_${this.formCat === c}`)
              }
            }
            .scrollable(ScrollDirection.Horizontal).scrollBar(BarState.Off).align(Alignment.Start).width('100%')
          }
          .width('100%').alignItems(HorizontalAlign.Start)

          if (this.addMode === 'item' && this.formCat === '衣物') {
            Column({ space: 6 }) {
              Text('季节').fontSize(12).fontColor(this.t.text2)
              Scroll() {
                Row({ space: 8 }) {
                  ForEach(SEASONS, (se: string) => {
                    Text(se)
                      .fontSize(12).fontWeight(FontWeight.Medium)
                      .fontColor(this.formSeason === se ? this.t.brandOnSolid : this.t.text2)
                      .backgroundColor(this.formSeason === se ? this.t.brand : this.t.surface)
                      .border({ width: 1, color: this.formSeason === se ? this.t.brand : this.t.hairline, radius: 16 })
                      .borderRadius(16).padding({ left: 12, right: 12, top: 6, bottom: 6 })
                      .onClick(() => { this.formSeason = se; })
                  }, (se: string) => `${se}_${this.formSeason === se}`)
                }
              }
              .scrollable(ScrollDirection.Horizontal).scrollBar(BarState.Off).align(Alignment.Start).width('100%')
            }
            .width('100%').alignItems(HorizontalAlign.Start)
          }

          if (this.addMode === 'sub') {
            Column({ space: 8 }) {
              Text('计费周期').fontSize(12).fontColor(this.t.text2)
              Scroll() {
                Row({ space: 8 }) {
                  ForEach(['week', 'month', 'quarter', 'year', 'custom'] as SubCycle[], (cy: SubCycle) => {
                    Text(cy === 'week' ? '每周' : (cy === 'month' ? '每月' : (cy === 'quarter' ? '每季' : (cy === 'year' ? '每年' : '自定义'))))
                      .fontSize(12).fontWeight(FontWeight.Medium)
                      .fontColor(this.formCycle === cy ? this.t.brandOnSolid : this.t.text2)
                      .backgroundColor(this.formCycle === cy ? this.t.brand : this.t.surface)
                      .border({ width: 1, color: this.formCycle === cy ? this.t.brand : this.t.hairline, radius: 16 })
                      .borderRadius(16).padding({ left: 12, right: 12, top: 6, bottom: 6 })
                      .onClick(() => { this.formCycle = cy; })
                  }, (cy: SubCycle) => `cy_${cy}_${this.formCycle === cy}`)
                }
              }
              .scrollable(ScrollDirection.Horizontal).scrollBar(BarState.Off).align(Alignment.Start).width('100%')

              if (this.formCycle === 'custom') {
                TextInput({ text: this.formCustomDays, placeholder: '周期天数（如 45）' })
                  .type(InputType.Number).height(40).fontSize(14)
                  .fontColor(this.t.text1).backgroundColor(this.t.subtle).borderRadius(10)
                  .onChange((val: string) => { this.formCustomDays = val; })
              }
            }
            .width('100%').alignItems(HorizontalAlign.Start)
          }

          if (this.addMode !== 'sub') {
            Column({ space: 6 }) {
              Text('存放位置（选填）').fontSize(12).fontColor(this.t.text2)
              TextInput({
                text: this.formLocation,
                placeholder: this.addMode === 'item' ? '主卧衣柜 / 书桌' : '冰箱 / 浴室镜柜'
              })
                .height(42).fontSize(14).fontColor(this.t.text1).backgroundColor(this.t.subtle).borderRadius(10)
                .onChange((val: string) => { this.formLocation = val; })
            }
            .width('100%').alignItems(HorizontalAlign.Start)
          }

          if (this.editingId >= 0 && this.addMode === 'item' && this.editingItemRetired) {
            Column({ space: 10 }) {
              Row() {
                Text('断舍离记录').fontSize(13).fontWeight(FontWeight.Medium).fontColor(this.t.text1)
                Text(calcRetirePreviewSummary(this.formDate, this.formPrice, this.retireDatePick, this.retireReasonPick, this.retireResaleText))
                  .fontSize(11.5).fontWeight(FontWeight.Medium).fontColor(this.t.brandInk)
              }
              .width('100%').justifyContent(FlexAlign.SpaceBetween)

              Column({ space: 6 }) {
                Text('送别日期').fontSize(12).fontColor(this.t.text2)
                Row() {
                  Text(this.retireDatePick).fontSize(14).fontColor(this.t.text1)
                }
                .width('100%').height(40).padding({ left: 12, right: 12 })
                .backgroundColor(this.t.surface).borderRadius(10)
                .onClick(() => { this.openDatePicker(this.retireDatePick, (d: string) => { this.retireDatePick = d; }); })
              }
              .width('100%').alignItems(HorizontalAlign.Start)

              Row({ space: 8 }) {
                ForEach(RETIRE_REASONS, (rs: string) => {
                  Text(rs)
                    .fontSize(12).fontWeight(FontWeight.Medium)
                    .fontColor(this.retireReasonPick === rs ? this.t.brandOnSolid : this.t.text2)
                    .backgroundColor(this.retireReasonPick === rs ? this.t.brand : this.t.surface)
                    .border({ width: 1, color: this.retireReasonPick === rs ? this.t.brand : this.t.hairline, radius: 16 })
                    .borderRadius(16).padding({ left: 12, right: 12, top: 6, bottom: 6 })
                    .onClick(() => { this.retireReasonPick = rs; })
                }, (rs: string) => `er_${rs}_${this.retireReasonPick === rs}`)
              }

              if (this.retireReasonPick === '出闲置') {
                TextInput({ text: this.retireResaleText, placeholder: '回血金额（元，选填）' })
                  .type(InputType.NUMBER_DECIMAL).height(40).fontSize(14)
                  .fontColor(this.t.text1).backgroundColor(this.t.surface).borderRadius(10)
                  .onChange((val: string) => { this.retireResaleText = val; })
              }
            }
            .width('100%').padding(14).backgroundColor(this.t.subtle).borderRadius(14).alignItems(HorizontalAlign.Start)
          }
        }
        .width('100%')
        .padding({ left: 20, right: 20, top: 8, bottom: 20 })
      }
      .align(Alignment.Top)
      .width('100%')
      .layoutWeight(1)
      .scrollBar(BarState.Off)

      // Sticky bottom save bar (tablet-safe)
      Column() {
        Button(this.editingId >= 0 ? '保存修改' : '保存')
          .width('100%')
          .height(46)
          .borderRadius(12)
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.t.brandOnSolid)
          .backgroundColor(this.t.brand)
          .enabled(!this.dataBusy && this.cutoutRevision !== this.photoRevision)
          .onClick(() => { this.handleSave(); })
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
