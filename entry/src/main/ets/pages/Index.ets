import { common } from '@kit.AbilityKit';
import { promptAction, window } from '@kit.ArkUI';
import {
  AppData,
  AvatarId,
  AvatarOption,
  calcFreshBucket,
  calcSubRenewal,
  computeSummary,
  createEmptyData,
  FreshLog,
  FreshRecord,
  getAvatarResource,
  ItemRecord,
  nowShortTime,
  reorderBySubset,
  SubRecord,
  SummaryData,
  ThemeMode,
  todayStr
} from '../model/Models';
import { BackupStore, PreparedBackup } from '../storage/BackupStore';
import { DataStore } from '../storage/DataStore';
import { getTheme, ThemeTokens } from '../theme/Theme';
import { clearAllSandboxPhotos } from '../utils/MediaHelper';
import { SearchResultsView } from '../components/Cards';
import { HomeTab } from '../components/HomeTab';
import { ItemsTab } from '../components/ItemsTab';
import { SubsTab } from '../components/SubsTab';
import { FreshFilterKind, FreshTab } from '../components/FreshTab';
import { AddEditSheet, AddMode } from '../components/AddEditSheet';
import { ArchivePosterSheet } from '../components/ArchivePosterSheet';
import { FreshDetailSheet, RetireItemSheet } from '../components/DetailSheets';
import { AvatarPickerSheet, PrivacyPolicyDialog, SettingsSheet } from '../components/SettingsSheets';

type TabKey = 'home' | 'items' | 'subs' | 'fresh';
type SheetKind = 'none' | 'add' | 'itemDetail' | 'freshDetail' | 'settings' | 'avatar' | 'poster';

@Entry
@Component
struct Index {
  @StorageProp('systemIsDark') systemIsDark: boolean = false;
  @StorageProp('topAvoidVp') topAvoidVp: number = 38;
  @StorageProp('bottomAvoidVp') bottomAvoidVp: number = 20;
  @StorageProp('foregroundTick') @Watch('onForegroundTick') foregroundTick: number = 0;
  @StorageProp('widgetRoute') @Watch('onWidgetRoute') widgetRoute: string = '';

  @State items: ItemRecord[] = [];
  @State subs: SubRecord[] = [];
  @State fresh: FreshRecord[] = [];
  @State themeMode: ThemeMode = 'system';
  @State avatarId: AvatarId = 'cat';
  @State privacyAccepted: boolean = true;
  @State summary: SummaryData = computeSummary(createEmptyData(true, 'system'));
  @State dataRev: number = 0;
  @State dataReadError: boolean = false;
  @State dataBusy: boolean = false;

  @State activeTab: TabKey = 'home';
  @State searchQuery: string = '';
  @State showSearchBar: boolean = false;
  @State whisperOffset: number = 0;

  @State itemStatusFilter: 'active' | 'retired' = 'active';
  @State itemCatFilter: string = '全部';
  @State itemViewMode: 'list' | 'grid' = 'list';
  @State freshFilter: FreshFilterKind = 'all';

  @State showSheet: boolean = false;
  @State sheetKind: SheetKind = 'none';
  @State editingId: number = -1;
  @State addMode: AddMode = 'item';
  @State selectedItemId: number = -1;
  @State selectedFreshId: number = -1;

  @State backupBusy: boolean = false;
  @State backupMessage: string = '';
  @State pendingBackup: PreparedBackup | null = null;

  @State showPrivacyPolicy: boolean = false;
  @State toastMessage: string = '';
  @State canUndo: boolean = false;

  private lastCalcDate: string = '';
  private dateRefreshTimer: number = -1;
  private undoSnapshotJson: string = '';
  private toastTimer: number = -1;

  private getCtx(): common.UIAbilityContext {
    return this.getUIContext().getHostContext() as common.UIAbilityContext;
  }

  private getT(): ThemeTokens {
    const dark = this.themeMode === 'dark' || (this.themeMode === 'system' && this.systemIsDark);
    return getTheme(dark);
  }

  private currentAppData(): AppData {
    return {
      version: 1,
      privacyAccepted: this.privacyAccepted,
      themeMode: this.themeMode,
      avatarId: this.avatarId,
      items: this.items,
      subs: this.subs,
      fresh: this.fresh
    };
  }

  private syncSystemBar(): void {
    try {
      const win = AppStorage.get<window.Window>('mainWindow');
      if (win) {
        const isDark = this.getT().isDark;
        win.setWindowSystemBarProperties({
          statusBarContentColor: isDark ? '#F3EEE7' : '#231F1B',
          navigationBarContentColor: isDark ? '#F3EEE7' : '#231F1B'
        }).catch(() => {});
      }
    } catch (_e) {}
  }

  private applyAppData(next: AppData): void {
    const resolvedAvatar: AvatarId = next.avatarId ? next.avatarId : this.avatarId;
    const normalized: AppData = {
      version: next.version,
      privacyAccepted: next.privacyAccepted,
      themeMode: next.themeMode,
      avatarId: resolvedAvatar,
      items: next.items.slice(),
      subs: next.subs.slice(),
      fresh: next.fresh.slice()
    };
    const summary = computeSummary(normalized);
    this.privacyAccepted = normalized.privacyAccepted;
    this.themeMode = normalized.themeMode;
    this.avatarId = resolvedAvatar;
    this.items = normalized.items;
    this.subs = normalized.subs;
    this.fresh = normalized.fresh;
    this.summary = summary;
    this.lastCalcDate = todayStr();
    this.dataRev = this.dataRev + 1;
    this.syncSystemBar();
  }

  private canWriteData(): boolean {
    return !this.dataBusy && !this.dataReadError && !this.backupBusy;
  }

  private async commitAppData(next: AppData, undoable: boolean = false): Promise<boolean> {
    if (!this.canWriteData()) {
      return false;
    }
    const undoSnapshot = undoable ? JSON.stringify(this.currentAppData()) : '';
    this.dataBusy = true;
    next.avatarId = next.avatarId || this.avatarId;
    try {
      await DataStore.replaceData(this.getCtx(), next);
      this.applyAppData(next);
      if (undoable) {
        this.undoSnapshotJson = undoSnapshot;
      }
      return true;
    } catch (_e) {
      this.showSaveError('保存失败，请检查存储空间后重试');
      return false;
    } finally {
      this.dataBusy = false;
      if (this.widgetRoute.length > 0) {
        setTimeout(() => { this.onWidgetRoute(); }, 0);
      }
    }
  }

  private showSaveError(message: string): void {
    try {
      this.getUIContext().getPromptAction().showToast({ message, showMode: promptAction.ToastShowMode.TOP_MOST });
    } catch (_e) {
      this.triggerToast(message);
    }
  }

  private triggerToast(msg: string, withUndo: boolean = false): void {
    if (this.toastTimer >= 0) {
      clearTimeout(this.toastTimer);
    }
    this.toastMessage = msg;
    this.canUndo = withUndo;
    this.toastTimer = setTimeout(() => {
      this.toastMessage = '';
      this.canUndo = false;
      this.toastTimer = -1;
    }, 3200);
  }

  private async performUndo(): Promise<void> {
    if (this.undoSnapshotJson.length === 0 || !this.canWriteData()) {
      return;
    }
    try {
      const restored = JSON.parse(this.undoSnapshotJson) as AppData;
      if (await this.commitAppData(restored)) {
        this.undoSnapshotJson = '';
        this.toastMessage = '';
        this.canUndo = false;
      }
    } catch (_e) {}
  }

  // ==================== LIFECYCLE & WIDGET ROUTE ====================

  private refreshIfDateChanged(): void {
    const today = todayStr();
    if (this.lastCalcDate.length > 0 && today !== this.lastCalcDate) {
      const current = this.currentAppData();
      this.lastCalcDate = today;
      this.summary = computeSummary(current);
      this.dataRev = this.dataRev + 1;
      DataStore.refreshAllWidgets(this.getCtx(), current);
    }
  }

  private stopDateRefreshTimer(): void {
    if (this.dateRefreshTimer >= 0) {
      clearTimeout(this.dateRefreshTimer);
      this.dateRefreshTimer = -1;
    }
  }

  private scheduleDateRefresh(): void {
    this.stopDateRefreshTimer();
    const now = new Date();
    const tomorrow = new Date(now.getFullYear(), now.getMonth(), now.getDate() + 1);
    const delay = Math.max(1, tomorrow.getTime() - now.getTime());
    this.dateRefreshTimer = setTimeout(() => {
      this.dateRefreshTimer = -1;
      this.refreshIfDateChanged();
      this.scheduleDateRefresh();
    }, delay);
  }

  private onForegroundTick(): void {
    this.refreshIfDateChanged();
    this.onWidgetRoute();
  }

  aboutToAppear(): void {
    BackupStore.clearAbandonedStages(this.getCtx());
    this.reloadAppData();
  }

  private reloadAppData(): void {
    try {
      this.applyAppData(DataStore.loadData(this.getCtx()));
      this.dataReadError = false;
      this.onWidgetRoute();
    } catch (_e) {
      this.dataReadError = true;
    }
  }

  onPageShow(): void {
    this.refreshIfDateChanged();
    this.scheduleDateRefresh();
    this.onWidgetRoute();
  }

  onPageHide(): void {
    this.stopDateRefreshTimer();
  }

  aboutToDisappear(): void {
    this.stopDateRefreshTimer();
  }

  private onWidgetRoute(): void {
    if (!this.widgetRoute || !this.canWriteData()) {
      return;
    }
    const parts = this.widgetRoute.split(':');
    const kind = parts[0];
    const id = Number(parts[1]);
    AppStorage.setOrCreate<string>('widgetRoute', '');
    this.cancelBackupRestore();
    this.searchQuery = '';
    this.showSearchBar = false;
    if (kind === 'fresh') {
      this.activeTab = 'fresh';
      const record = this.fresh.find((f: FreshRecord) => f.id === id);
      this.freshFilter = record?.status === 'done' ? 'done' : 'all';
      if (record) {
        this.openFreshDetail(id);
      } else {
        this.closeSheet();
      }
    } else if (kind === 'sub') {
      this.activeTab = 'subs';
      const record = this.subs.find((sub: SubRecord) => sub.id === id);
      if (record) {
        this.openEditSubSheet(record);
      } else {
        this.closeSheet();
      }
    }
  }

  // ==================== SHEET NAVIGATION ====================

  private closeSheet(): void {
    this.showSheet = false;
    this.sheetKind = 'none';
    this.editingId = -1;
  }

  private openAddSheet(preferredMode?: AddMode): void {
    this.editingId = -1;
    this.addMode = preferredMode ? preferredMode : (
      this.activeTab === 'subs' ? 'sub' : (this.activeTab === 'fresh' ? 'fresh' : 'item')
    );
    this.sheetKind = 'add';
    this.showSheet = true;
  }

  private openEditItemSheet(it: ItemRecord): void {
    this.editingId = it.id;
    this.addMode = 'item';
    this.sheetKind = 'add';
    this.showSheet = true;
  }

  private openEditSubSheet(s: SubRecord): void {
    this.editingId = s.id;
    this.addMode = 'sub';
    this.sheetKind = 'add';
    this.showSheet = true;
  }

  private openEditFreshSheet(f: FreshRecord): void {
    this.editingId = f.id;
    this.addMode = 'fresh';
    this.sheetKind = 'add';
    this.showSheet = true;
  }

  private openItemDetail(id: number): void {
    this.selectedItemId = id;
    this.sheetKind = 'itemDetail';
    this.showSheet = true;
  }

  private openFreshDetail(id: number): void {
    this.selectedFreshId = id;
    this.sheetKind = 'freshDetail';
    this.showSheet = true;
  }

  private openSettings(): void {
    this.cancelBackupRestore();
    this.backupMessage = '';
    this.sheetKind = 'settings';
    this.showSheet = true;
  }

  private openAvatarPicker(): void {
    this.sheetKind = 'avatar';
    this.showSheet = true;
  }

  private openPosterSheet(): void {
    this.sheetKind = 'poster';
    this.showSheet = true;
  }

  // ==================== BACKUP & CLEAR ====================

  private cancelBackupRestore(): void {
    BackupStore.discard(this.pendingBackup);
    this.pendingBackup = null;
  }

  private async exportBackup(): Promise<void> {
    if (!this.canWriteData()) {
      return;
    }
    this.cancelBackupRestore();
    this.backupBusy = true;
    this.backupMessage = '正在打包记录和照片…';
    try {
      const location = await BackupStore.exportFile(this.getCtx(), this.currentAppData());
      this.backupMessage = location ? `已保存备份到${location}` : '';
    } catch (error) {
      this.backupMessage = error instanceof Error && error.message ? error.message : '备份导出失败';
    } finally {
      this.backupBusy = false;
      this.onWidgetRoute();
    }
  }

  private async selectBackup(): Promise<void> {
    if (this.backupBusy || this.dataBusy) {
      return;
    }
    this.cancelBackupRestore();
    this.backupBusy = true;
    this.backupMessage = '正在检查备份文件…';
    try {
      const prepared = await BackupStore.selectBackup(this.getCtx());
      this.pendingBackup = prepared;
      this.backupMessage = prepared ? '' : '';
    } catch (error) {
      this.backupMessage = error instanceof Error && error.message ? error.message : '备份文件读取失败';
    } finally {
      this.backupBusy = false;
      this.onWidgetRoute();
    }
  }

  private async confirmBackupRestore(): Promise<void> {
    if (!this.pendingBackup || this.backupBusy || this.dataBusy) {
      return;
    }
    this.backupBusy = true;
    this.backupMessage = '正在恢复记录和照片…';
    try {
      const restored = await BackupStore.restore(this.getCtx(), this.pendingBackup);
      this.undoSnapshotJson = '';
      this.applyAppData(restored);
      this.dataReadError = false;
      this.backupMessage = '备份已恢复';
      this.triggerToast('备份已恢复');
    } catch (_e) {
      this.backupMessage = '恢复失败，请检查本机存储空间后重试';
    } finally {
      this.cancelBackupRestore();
      this.backupBusy = false;
      this.onWidgetRoute();
    }
  }

  private async clearLocalData(): Promise<void> {
    if (!await this.commitAppData(createEmptyData(true, this.themeMode))) {
      this.backupMessage = '清空失败，原记录和照片已保留';
      return;
    }
    this.undoSnapshotJson = '';
    this.canUndo = false;
    const context = this.getCtx();
    BackupStore.clearAbandonedStages(context);
    if (!clearAllSandboxPhotos(context)) {
      this.backupMessage = '记录已清空，部分照片未能删除，请重试清空';
      return;
    }
    this.closeSheet();
    this.triggerToast('已清空全部本地记录与照片');
  }

  // ==================== MUTATIONS & REORDER ====================

  private async saveItem(rec: ItemRecord, isEdit: boolean): Promise<boolean> {
    const nextItems = isEdit
      ? this.items.map((x: ItemRecord) => x.id === rec.id ? rec : x)
      : [rec].concat(this.items);
    if (!await this.commitAppData({
      version: 1, privacyAccepted: this.privacyAccepted, themeMode: this.themeMode,
      items: nextItems, subs: this.subs, fresh: this.fresh
    })) {
      return false;
    }
    this.closeSheet();
    this.triggerToast(isEdit ? `已更新「${rec.name}」` : `已记下「${rec.name}」`);
    return true;
  }

  private async saveSub(rec: SubRecord, isEdit: boolean): Promise<boolean> {
    const nextSubs = isEdit
      ? this.subs.map((x: SubRecord) => x.id === rec.id ? rec : x)
      : [rec].concat(this.subs);
    if (!await this.commitAppData({
      version: 1, privacyAccepted: this.privacyAccepted, themeMode: this.themeMode,
      items: this.items, subs: nextSubs, fresh: this.fresh
    })) {
      return false;
    }
    this.closeSheet();
    this.triggerToast(isEdit ? `已更新订阅「${rec.name}」` : `已添加订阅「${rec.name}」`);
    return true;
  }

  private async saveFresh(rec: FreshRecord, isEdit: boolean): Promise<boolean> {
    const nextFresh = isEdit
      ? this.fresh.map((x: FreshRecord) => x.id === rec.id ? rec : x)
      : [rec].concat(this.fresh);
    if (!await this.commitAppData({
      version: 1, privacyAccepted: this.privacyAccepted, themeMode: this.themeMode,
      items: this.items, subs: this.subs, fresh: nextFresh
    })) {
      return false;
    }
    this.closeSheet();
    this.triggerToast(isEdit ? `已更新「${rec.name}」` : `已添加保鲜「${rec.name}」`);
    return true;
  }

  private async renewSub(id: number): Promise<void> {
    const nextSubs = this.subs.slice();
    let targetName = '';
    for (let i = 0; i < nextSubs.length; i++) {
      if (nextSubs[i].id === id) {
        const s = nextSubs[i];
        const renewal = calcSubRenewal(s);
        if (!renewal) {
          this.showSaveError('无法计算下次扣费日期，请检查周期天数');
          return;
        }
        targetName = s.name;
        nextSubs[i] = {
          id: s.id, name: s.name, cat: s.cat, icon: s.icon, price: s.price,
          cycle: s.cycle, customDays: s.customDays, nextDate: renewal.nextDate,
          billingDay: renewal.billingDay, status: 'active'
        };
        break;
      }
    }
    if (!await this.commitAppData({
      version: 1, privacyAccepted: this.privacyAccepted, themeMode: this.themeMode,
      items: this.items, subs: nextSubs, fresh: this.fresh
    }, true)) {
      return;
    }
    this.triggerToast(`已续费「${targetName}」`, true);
  }

  private async toggleSubStatus(id: number): Promise<void> {
    const nextSubs = this.subs.slice();
    let msg = '';
    for (let i = 0; i < nextSubs.length; i++) {
      if (nextSubs[i].id === id) {
        const s = nextSubs[i];
        const nextStatus = s.status === 'active' ? 'stopped' : 'active';
        msg = nextStatus === 'stopped' ? `已停订「${s.name}」` : `已恢复「${s.name}」`;
        nextSubs[i] = {
          id: s.id, name: s.name, cat: s.cat, icon: s.icon, price: s.price,
          cycle: s.cycle, customDays: s.customDays, nextDate: s.nextDate,
          billingDay: s.billingDay, status: nextStatus
        };
        break;
      }
    }
    if (await this.commitAppData({
      version: 1, privacyAccepted: this.privacyAccepted, themeMode: this.themeMode,
      items: this.items, subs: nextSubs, fresh: this.fresh
    }, true)) {
      this.triggerToast(msg, true);
    }
  }

  private async deleteSub(id: number): Promise<void> {
    const nextSubs = this.subs.filter((s: SubRecord) => s.id !== id);
    if (await this.commitAppData({
      version: 1, privacyAccepted: this.privacyAccepted, themeMode: this.themeMode,
      items: this.items, subs: nextSubs, fresh: this.fresh
    }, true)) {
      this.triggerToast('已删除订阅', true);
    }
  }

  private async consumeFresh(id: number, delta: number): Promise<void> {
    const nextFresh = this.fresh.slice();
    let msg = '';
    let becameDone = false;
    for (let i = 0; i < nextFresh.length; i++) {
      if (nextFresh[i].id === id) {
        const f = nextFresh[i];
        const nextQty = Math.max(0, f.qty + delta);
        const logEntry: FreshLog = {
          text: delta < 0 ? `拿走 ${Math.abs(delta)} ${f.unit}` : `放回 ${delta} ${f.unit}`,
          time: nowShortTime()
        };
        const nextStatus = nextQty === 0 ? 'done' : 'active';
        becameDone = nextStatus === 'done';
        msg = nextQty === 0 ? `「${f.name}」已全部用完` : `「${f.name}」剩余 ${nextQty}${f.unit}`;
        nextFresh[i] = {
          id: f.id, name: f.name, cat: f.cat, location: f.location, icon: f.icon,
          expireDate: f.expireDate, qty: nextQty, initQty: f.initQty, unit: f.unit,
          status: nextStatus, logs: [logEntry].concat(f.logs).slice(0, 8)
        };
        break;
      }
    }
    if (!await this.commitAppData({
      version: 1, privacyAccepted: this.privacyAccepted, themeMode: this.themeMode,
      items: this.items, subs: this.subs, fresh: nextFresh
    }, true)) {
      return;
    }
    if (this.sheetKind === 'freshDetail' && becameDone) {
      this.closeSheet();
    }
    this.triggerToast(msg, true);
  }

  private async consumeFreshAll(id: number): Promise<void> {
    const nextFresh = this.fresh.slice();
    let targetName = '';
    for (let i = 0; i < nextFresh.length; i++) {
      if (nextFresh[i].id === id) {
        const f = nextFresh[i];
        targetName = f.name;
        const logEntry: FreshLog = { text: `全部用完 (${f.qty} ${f.unit})`, time: nowShortTime() };
        nextFresh[i] = {
          id: f.id, name: f.name, cat: f.cat, location: f.location, icon: f.icon,
          expireDate: f.expireDate, qty: 0, initQty: f.initQty, unit: f.unit,
          status: 'done', logs: [logEntry].concat(f.logs).slice(0, 8)
        };
        break;
      }
    }
    if (await this.commitAppData({
      version: 1, privacyAccepted: this.privacyAccepted, themeMode: this.themeMode,
      items: this.items, subs: this.subs, fresh: nextFresh
    }, true)) {
      this.closeSheet();
      this.triggerToast(`「${targetName}」已全部用完`, true);
    }
  }

  private async restoreFresh(id: number): Promise<void> {
    const nextFresh = this.fresh.slice();
    let targetName = '';
    for (let i = 0; i < nextFresh.length; i++) {
      if (nextFresh[i].id === id) {
        const f = nextFresh[i];
        targetName = f.name;
        const restoredQty = Math.max(1, f.initQty);
        const logEntry: FreshLog = { text: `补货恢复 ${restoredQty} ${f.unit}`, time: nowShortTime() };
        nextFresh[i] = {
          id: f.id, name: f.name, cat: f.cat, location: f.location, icon: f.icon,
          expireDate: f.expireDate, qty: restoredQty, initQty: restoredQty, unit: f.unit,
          status: 'active', logs: [logEntry].concat(f.logs).slice(0, 8)
        };
        break;
      }
    }
    if (await this.commitAppData({
      version: 1, privacyAccepted: this.privacyAccepted, themeMode: this.themeMode,
      items: this.items, subs: this.subs, fresh: nextFresh
    }, true)) {
      if (this.sheetKind === 'freshDetail') {
        this.closeSheet();
      }
      this.triggerToast(`已恢复「${targetName}」`, true);
    }
  }

  private async deleteFresh(id: number): Promise<void> {
    const nextFresh = this.fresh.filter((f: FreshRecord) => f.id !== id);
    if (await this.commitAppData({
      version: 1, privacyAccepted: this.privacyAccepted, themeMode: this.themeMode,
      items: this.items, subs: this.subs, fresh: nextFresh
    }, true)) {
      this.closeSheet();
      this.triggerToast('已删除保鲜记录', true);
    }
  }

  private async retireItem(id: number, retireDate: string, reason: string, resale: number): Promise<void> {
    const nextItems = this.items.slice();
    let targetName = '';
    for (let i = 0; i < nextItems.length; i++) {
      if (nextItems[i].id === id) {
        const it = nextItems[i];
        targetName = it.name;
        nextItems[i] = {
          id: it.id, name: it.name, cat: it.cat, season: it.season, location: it.location,
          icon: it.icon, photoPath: it.photoPath, price: it.price, buyDate: it.buyDate,
          status: 'retired',
          retireDate: retireDate.length > 0 ? retireDate : todayStr(),
          resale: reason === '出闲置' ? resale : 0,
          retireReason: reason
        };
        break;
      }
    }
    if (await this.commitAppData({
      version: 1, privacyAccepted: this.privacyAccepted, themeMode: this.themeMode,
      items: nextItems, subs: this.subs, fresh: this.fresh
    }, true)) {
      this.closeSheet();
      this.triggerToast(`已送别「${targetName}」`, true);
    }
  }

  private async reactivateItem(id: number): Promise<void> {
    const nextItems = this.items.slice();
    for (let i = 0; i < nextItems.length; i++) {
      if (nextItems[i].id === id) {
        const it = nextItems[i];
        nextItems[i] = {
          id: it.id, name: it.name, cat: it.cat, season: it.season, location: it.location,
          icon: it.icon, photoPath: it.photoPath, price: it.price, buyDate: it.buyDate,
          status: 'active', retireDate: '', resale: 0, retireReason: ''
        };
        break;
      }
    }
    if (await this.commitAppData({
      version: 1, privacyAccepted: this.privacyAccepted, themeMode: this.themeMode,
      items: nextItems, subs: this.subs, fresh: this.fresh
    }, true)) {
      this.closeSheet();
      this.triggerToast('已恢复在役', true);
    }
  }

  private async deleteItem(id: number): Promise<void> {
    const nextItems = this.items.filter((i: ItemRecord) => i.id !== id);
    if (await this.commitAppData({
      version: 1, privacyAccepted: this.privacyAccepted, themeMode: this.themeMode,
      items: nextItems, subs: this.subs, fresh: this.fresh
    }, true)) {
      this.closeSheet();
      this.triggerToast('已删除好物', true);
    }
  }

  private async setAvatar(opt: AvatarOption, closeAfter: boolean): Promise<void> {
    if (await this.commitAppData({
      version: 1, privacyAccepted: this.privacyAccepted, themeMode: this.themeMode,
      avatarId: opt.id, items: this.items, subs: this.subs, fresh: this.fresh
    })) {
      if (closeAfter) {
        this.closeSheet();
      }
      this.triggerToast(`已切换头像为「${opt.label}」`);
    }
  }

  private async setThemeMode(mode: ThemeMode): Promise<void> {
    await this.commitAppData({
      version: 1, privacyAccepted: this.privacyAccepted, themeMode: mode,
      avatarId: this.avatarId, items: this.items, subs: this.subs, fresh: this.fresh
    });
  }

  private async applyReorder(next: AppData): Promise<void> {
    if (!await this.commitAppData(next)) {
      this.dataRev = this.dataRev + 1;
    }
  }

  private reorderItems(from: number, to: number): void {
    const filtered = this.items.filter((i: ItemRecord) =>
      i.status === this.itemStatusFilter && (this.itemCatFilter === '全部' || i.cat === this.itemCatFilter)
    );
    const nextItems = reorderBySubset(this.items, filtered, from, to);
    if (nextItems) {
      this.applyReorder({
        version: 1, privacyAccepted: this.privacyAccepted, themeMode: this.themeMode,
        avatarId: this.avatarId, items: nextItems, subs: this.subs, fresh: this.fresh
      });
    }
  }

  private reorderSubs(from: number, to: number): void {
    const active = this.subs.filter((s: SubRecord) => s.status === 'active');
    const stopped = this.subs.filter((s: SubRecord) => s.status !== 'active');
    const list = active.concat(stopped);
    if (from < 0 || to < 0 || from >= list.length || to >= list.length || from === to) {
      return;
    }
    const moved = list.splice(from, 1)[0];
    list.splice(to, 0, moved);
    const nextActive = list.filter((s: SubRecord) => s.status === 'active');
    const nextStopped = list.filter((s: SubRecord) => s.status !== 'active');
    this.applyReorder({
      version: 1, privacyAccepted: this.privacyAccepted, themeMode: this.themeMode,
      avatarId: this.avatarId, items: this.items, subs: nextActive.concat(nextStopped), fresh: this.fresh
    });
  }

  private reorderFresh(from: number, to: number): void {
    const filtered = this.freshFilter === 'done'
      ? this.fresh.filter((f: FreshRecord) => f.status === 'done')
      : this.fresh.filter((f: FreshRecord) =>
          f.status === 'active' && (this.freshFilter === 'all' || calcFreshBucket(f).bucket === this.freshFilter)
        );
    const nextFresh = reorderBySubset(this.fresh, filtered, from, to);
    if (nextFresh) {
      this.applyReorder({
        version: 1, privacyAccepted: this.privacyAccepted, themeMode: this.themeMode,
        avatarId: this.avatarId, items: this.items, subs: this.subs, fresh: nextFresh
      });
    }
  }

  // ==================== CHROME BUILDERS ====================

  private pageTitle(): string {
    if (this.activeTab === 'items') { return '好物清单'; }
    if (this.activeTab === 'subs') { return '周期订阅'; }
    if (this.activeTab === 'fresh') { return '保鲜管家'; }
    return '拾物记';
  }

  private isAllEmpty(): boolean {
    return this.items.length === 0 && this.subs.length === 0 && this.fresh.length === 0;
  }

  @Builder
  private buildHeader() {
    Row() {
      Row({ space: 10 }) {
        Image(getAvatarResource(this.avatarId))
          .width(38).height(38).borderRadius(12)
          .border({ width: 1, color: this.getT().hairline, radius: 12 }).clip(true)
          .onClick(() => {
            if (this.canWriteData()) {
              this.openAvatarPicker();
            }
          })

        Text(this.pageTitle())
          .fontSize(20).fontWeight(FontWeight.Medium).fontColor(this.getT().text1)
      }

      Row({ space: 8 }) {
        if (!this.dataReadError && !this.isAllEmpty()) {
          Column() {
            Image($r('app.media.ic_search')).width(17).height(17)
          }
          .width(36).height(36)
          .backgroundColor((this.showSearchBar || this.searchQuery.length > 0) ? this.getT().brandSoft : this.getT().surface)
          .borderRadius(12)
          .border({
            width: 1,
            color: (this.showSearchBar || this.searchQuery.length > 0) ? this.getT().brand : this.getT().hairline,
            radius: 12
          })
          .justifyContent(FlexAlign.Center)
          .onClick(() => {
            if (this.showSearchBar || this.searchQuery.length > 0) {
              this.searchQuery = '';
              this.showSearchBar = false;
            } else {
              this.showSearchBar = true;
            }
          })
        }

        Column() {
          Image($r('app.media.ic_settings')).width(18).height(18)
        }
        .width(36).height(36).backgroundColor(this.getT().surface)
        .borderRadius(12).border({ width: 1, color: this.getT().hairline, radius: 12 })
        .justifyContent(FlexAlign.Center)
        .onClick(() => { this.openSettings(); })
      }
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: this.topAvoidVp + 8, bottom: 8 })
    .justifyContent(FlexAlign.SpaceBetween)
    .alignItems(VerticalAlign.Center)
  }

  @Builder
  private buildSearchBar() {
    Row({ space: 8 }) {
      Image($r('app.media.ic_search')).width(16).height(16)
      TextInput({ text: this.searchQuery, placeholder: '搜名称、衣物、位置' })
        .layoutWeight(1).height(40).padding({ left: 0, right: 0 })
        .fontSize(14).fontColor(this.getT().text1).placeholderColor(this.getT().text3)
        .backgroundColor(Color.Transparent)
        .onChange((val: string) => { this.searchQuery = val; })

      if (this.searchQuery.length > 0) {
        Text('×')
          .width(24).height(24).textAlign(TextAlign.Center).fontSize(14)
          .fontColor(this.getT().text2).backgroundColor(this.getT().subtle).borderRadius(12)
          .onClick(() => { this.searchQuery = ''; })
      }
      Text('收起')
        .fontSize(12).fontColor(this.getT().text3).padding({ left: 4, right: 2 })
        .onClick(() => {
          this.searchQuery = '';
          this.showSearchBar = false;
        })
    }
    .width('100%').height(40).padding({ left: 12, right: 10 })
    .backgroundColor(this.getT().surface)
    .border({ width: 1, color: this.getT().hairline, radius: 12 })
    .borderRadius(12).margin({ bottom: 12 })
  }

  @Builder
  private buildTabItem(key: TabKey, label: string, offIcon: Resource, onIcon: Resource) {
    Column({ space: 2 }) {
      Image(this.activeTab === key ? onIcon : offIcon).width(20).height(20)
      Text(label)
        .fontSize(11).fontWeight(FontWeight.Medium)
        .fontColor(this.activeTab === key ? this.getT().brandInk : this.getT().text3)
    }
    .layoutWeight(1).height(48).borderRadius(24)
    .backgroundColor(this.activeTab === key ? this.getT().brandSoft : Color.Transparent)
    .justifyContent(FlexAlign.Center)
    .onClick(() => { this.activeTab = key; })
  }

  @Builder
  private buildBottomDock() {
    Row({ space: 12 }) {
      Row() {
        this.buildTabItem('home', '总览', $r('app.media.ic_tab_home'), $r('app.media.ic_tab_home_on'))
        this.buildTabItem('items', '好物', $r('app.media.ic_tab_item'), $r('app.media.ic_tab_item_on'))
        this.buildTabItem('subs', '订阅', $r('app.media.ic_tab_sub'), $r('app.media.ic_tab_sub_on'))
        this.buildTabItem('fresh', '保鲜', $r('app.media.ic_tab_fresh'), $r('app.media.ic_tab_fresh_on'))
      }
      .layoutWeight(1).height(56).padding(4)
      .backgroundColor(this.getT().surface)
      .border({ width: 1, color: this.getT().hairline, radius: 28 }).borderRadius(28)
      .shadow({ radius: 16, color: '#1A181410', offsetY: 6 })

      Button({ type: ButtonType.Circle }) {
        Text('+').fontSize(26).fontWeight(FontWeight.Regular).fontColor(this.getT().brandOnSolid)
      }
      .width(56).height(56).backgroundColor(this.getT().brand)
      .shadow({ radius: 16, color: '#22181410', offsetY: 6 })
      .onClick(() => { this.openAddSheet(); })
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 8, bottom: this.bottomAvoidVp + 10 })
    .backgroundColor(this.getT().canvas)
  }

  @Builder
  private buildSheetContent() {
    Column() {
      if (this.sheetKind === 'add') {
        AddEditSheet({
          t: this.getT(),
          bottomAvoidVp: this.bottomAvoidVp,
          dataBusy: this.dataBusy,
          editingId: this.editingId,
          initialMode: this.addMode,
          editingItem: this.editingId >= 0 && this.addMode === 'item' ? this.items.find((x: ItemRecord) => x.id === this.editingId) : undefined,
          editingSub: this.editingId >= 0 && this.addMode === 'sub' ? this.subs.find((x: SubRecord) => x.id === this.editingId) : undefined,
          editingFresh: this.editingId >= 0 && this.addMode === 'fresh' ? this.fresh.find((x: FreshRecord) => x.id === this.editingId) : undefined,
          onSaveItem: (rec: ItemRecord, isEdit: boolean): Promise<boolean> => this.saveItem(rec, isEdit),
          onSaveSub: (rec: SubRecord, isEdit: boolean): Promise<boolean> => this.saveSub(rec, isEdit),
          onSaveFresh: (rec: FreshRecord, isEdit: boolean): Promise<boolean> => this.saveFresh(rec, isEdit),
          onToast: (msg: string): void => { this.triggerToast(msg); },
          onErrorToast: (msg: string): void => { this.showSaveError(msg); }
        })
      } else if (this.sheetKind === 'itemDetail') {
        if (this.items.find((i: ItemRecord) => i.id === this.selectedItemId)) {
          RetireItemSheet({
            t: this.getT(),
            bottomAvoidVp: this.bottomAvoidVp,
            item: this.items.find((i: ItemRecord) => i.id === this.selectedItemId)!,
            onConfirmRetire: (id: number, date: string, reason: string, resale: number): void => {
              this.retireItem(id, date, reason, resale);
            }
          })
        }
      } else if (this.sheetKind === 'freshDetail') {
        if (this.fresh.find((f: FreshRecord) => f.id === this.selectedFreshId)) {
          FreshDetailSheet({
            t: this.getT(),
            bottomAvoidVp: this.bottomAvoidVp,
            fresh: this.fresh.find((f: FreshRecord) => f.id === this.selectedFreshId)!,
            dataRev: this.dataRev,
            onEdit: (f: FreshRecord): void => { this.openEditFreshSheet(f); },
            onConsume: (id: number, delta: number): void => { this.consumeFresh(id, delta); },
            onConsumeAll: (id: number): void => { this.consumeFreshAll(id); },
            onRestore: (id: number): void => { this.restoreFresh(id); },
            onDelete: (id: number): void => { this.deleteFresh(id); }
          })
        }
      } else if (this.sheetKind === 'avatar') {
        AvatarPickerSheet({
          t: this.getT(),
          avatarId: this.avatarId,
          bottomAvoidVp: this.bottomAvoidVp,
          onSelect: (opt: AvatarOption): void => { this.setAvatar(opt, true); }
        })
      } else if (this.sheetKind === 'poster') {
        ArchivePosterSheet({
          t: this.getT(),
          bottomAvoidVp: this.bottomAvoidVp,
          avatarId: this.avatarId,
          appData: this.currentAppData(),
          summary: this.summary,
          onToast: (msg: string): void => { this.triggerToast(msg); },
          onErrorToast: (msg: string): void => { this.showSaveError(msg); }
        })
      } else if (this.sheetKind === 'settings') {
        SettingsSheet({
          t: this.getT(),
          avatarId: this.avatarId,
          themeMode: this.themeMode,
          bottomAvoidVp: this.bottomAvoidVp,
          backupBusy: this.backupBusy,
          backupMessage: this.backupMessage,
          pendingBackup: this.pendingBackup,
          dataBusy: this.dataBusy,
          dataReadError: this.dataReadError,
          onSelectAvatar: (opt: AvatarOption): void => { this.setAvatar(opt, false); },
          onSetThemeMode: (mode: ThemeMode): void => { this.setThemeMode(mode); },
          onExportBackup: (): void => { this.exportBackup(); },
          onSelectBackup: (): void => { this.selectBackup(); },
          onCancelBackupRestore: (): void => { this.cancelBackupRestore(); },
          onConfirmBackupRestore: (): void => { this.confirmBackupRestore(); },
          onClearAll: (): void => { this.clearLocalData(); },
          onOpenPrivacy: (): void => {
            this.closeSheet();
            this.showPrivacyPolicy = true;
          }
        })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.getT().surface)
  }

  build() {
    Stack({ alignContent: Alignment.Bottom }) {
      Column() {
        this.buildHeader()

        Scroll() {
          Column() {
            if (!this.dataReadError && (this.showSearchBar || this.searchQuery.length > 0)) {
              this.buildSearchBar()
            }

            if (this.dataReadError) {
              Column({ space: 12 }) {
                Text('无法读取本机台账').fontColor(this.getT().text1)
                Button('重新读取').onClick(() => { this.reloadAppData(); })
              }
              .width('100%')
              .padding(24)
            } else if (this.searchQuery.trim().length > 0) {
              SearchResultsView({
                t: this.getT(),
                query: this.searchQuery,
                items: this.items,
                subs: this.subs,
                fresh: this.fresh,
                dataRev: this.dataRev,
                onEditItem: (it: ItemRecord): void => { this.openEditItemSheet(it); },
                onEditSub: (s: SubRecord): void => { this.openEditSubSheet(s); },
                onEditFresh: (f: FreshRecord): void => { this.openEditFreshSheet(f); },
                onConsumeFresh: (id: number, delta: number): void => { this.consumeFresh(id, delta); }
              })
            } else if (this.activeTab === 'home') {
              HomeTab({
                t: this.getT(),
                avatarId: this.avatarId,
                summary: this.summary,
                isAllEmpty: this.isAllEmpty(),
                whisperOffset: this.whisperOffset,
                dataRev: this.dataRev,
                onCycleWhisper: (): void => { this.whisperOffset = this.whisperOffset + 1; },
                onOpenAvatar: (): void => { this.openAvatarPicker(); },
                onOpenAdd: (m: AddMode): void => { this.openAddSheet(m); },
                onGoItems: (grid: boolean): void => {
                  this.activeTab = 'items';
                  this.itemStatusFilter = 'active';
                  this.itemCatFilter = '全部';
                  if (grid) { this.itemViewMode = 'grid'; }
                },
                onGoSubs: (): void => { this.activeTab = 'subs'; },
                onGoFresh: (): void => { this.activeTab = 'fresh'; },
                onOpenPoster: (): void => { this.openPosterSheet(); },
                onEditItem: (it: ItemRecord): void => { this.openEditItemSheet(it); },
                onRetireItem: (id: number): void => { this.openItemDetail(id); },
                onReactivateItem: (id: number): void => { this.reactivateItem(id); },
                onDeleteItem: (id: number): void => { this.deleteItem(id); },
                onOpenFreshDetail: (id: number): void => { this.openFreshDetail(id); },
                onRenewSub: (id: number): void => { this.renewSub(id); },
                onConsumeFresh: (id: number, delta: number): void => { this.consumeFresh(id, delta); }
              })
            } else if (this.activeTab === 'items') {
              ItemsTab({
                t: this.getT(),
                themeMode: this.themeMode,
                items: this.items,
                statusFilter: this.itemStatusFilter,
                catFilter: this.itemCatFilter,
                viewMode: this.itemViewMode,
                dataRev: this.dataRev,
                onStatusChange: (st: 'active' | 'retired'): void => { this.itemStatusFilter = st; },
                onCatChange: (c: string): void => { this.itemCatFilter = c; },
                onViewChange: (vm: 'list' | 'grid'): void => { this.itemViewMode = vm; },
                onOpenAdd: (): void => { this.openAddSheet('item'); },
                onEditItem: (it: ItemRecord): void => { this.openEditItemSheet(it); },
                onRetireItem: (id: number): void => { this.openItemDetail(id); },
                onReactivateItem: (id: number): void => { this.reactivateItem(id); },
                onDeleteItem: (id: number): void => { this.deleteItem(id); },
                onReorder: (from: number, to: number): void => { this.reorderItems(from, to); }
              })
            } else if (this.activeTab === 'subs') {
              SubsTab({
                t: this.getT(),
                subs: this.subs,
                summary: this.summary,
                dataRev: this.dataRev,
                onOpenAdd: (): void => { this.openAddSheet('sub'); },
                onEditSub: (s: SubRecord): void => { this.openEditSubSheet(s); },
                onRenewSub: (id: number): void => { this.renewSub(id); },
                onToggleSub: (id: number): void => { this.toggleSubStatus(id); },
                onDeleteSub: (id: number): void => { this.deleteSub(id); },
                onReorder: (from: number, to: number): void => { this.reorderSubs(from, to); }
              })
            } else {
              FreshTab({
                t: this.getT(),
                fresh: this.fresh,
                summary: this.summary,
                freshFilter: this.freshFilter,
                dataRev: this.dataRev,
                onFilterChange: (f: FreshFilterKind): void => { this.freshFilter = f; },
                onOpenAdd: (): void => { this.openAddSheet('fresh'); },
                onEditFresh: (f: FreshRecord): void => { this.openEditFreshSheet(f); },
                onConsumeFresh: (id: number, delta: number): void => { this.consumeFresh(id, delta); },
                onConsumeAll: (id: number): void => { this.consumeFreshAll(id); },
                onRestoreFresh: (id: number): void => { this.restoreFresh(id); },
                onDeleteFresh: (id: number): void => { this.deleteFresh(id); },
                onReorder: (from: number, to: number): void => { this.reorderFresh(from, to); }
              })
            }
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 4, bottom: 24 })
        }
        .align(Alignment.Top)
        .layoutWeight(1)
        .width('100%')
        .scrollBar(BarState.Off)
        .enabled(!this.dataBusy)

        if (!this.dataReadError) {
          this.buildBottomDock()
        }
      }
      .width('100%')
      .height('100%')
      .backgroundColor(this.getT().canvas)
      .bindSheet($$this.showSheet, this.buildSheetContent(), {
        detents: [SheetSize.LARGE, SheetSize.MEDIUM],
        dragBar: true,
        showClose: true,
        backgroundColor: this.getT().surface,
        onWillDismiss: (action: DismissSheetAction) => {
          if (!this.backupBusy && !this.dataBusy) {
            action.dismiss();
          }
        },
        onDisappear: () => {
          this.cancelBackupRestore();
          this.sheetKind = 'none';
          this.editingId = -1;
        }
      })

      if (this.toastMessage.length > 0) {
        Row({ space: 10 }) {
          Image(getAvatarResource(this.avatarId))
            .width(24).height(24).borderRadius(8).clip(true)
          Text(this.toastMessage)
            .fontSize(13).fontWeight(FontWeight.Medium).fontColor(this.getT().text1)
          if (this.canUndo) {
            Text('撤销')
              .fontSize(13).fontWeight(FontWeight.Medium).fontColor(this.getT().brand)
              .onClick(() => { this.performUndo(); })
          }
        }
        .padding({ left: 12, right: 16, top: 8, bottom: 8 })
        .backgroundColor(this.getT().isDark ? '#F22B2723' : '#F7FFFBF6')
        .border({ width: 1, color: this.getT().isDark ? '#543A2C' : '#E8CFC0', radius: 22 })
        .borderRadius(22)
        .shadow({ radius: 16, color: this.getT().isDark ? '#4D000000' : '#1E231F1B', offsetY: 5 })
        .margin({ bottom: this.bottomAvoidVp + 78 })
      }

      if (this.showPrivacyPolicy) {
        PrivacyPolicyDialog({
          t: this.getT(),
          onDismiss: (): void => { this.showPrivacyPolicy = false; }
        })
      }
    }
    .width('100%')
    .height('100%')
  }
}
