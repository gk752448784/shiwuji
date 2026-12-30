import { common } from '@kit.AbilityKit';
import { preferences } from '@kit.ArkData';
import { formBindingData, formProvider } from '@kit.FormKit';
import { AppData, buildWidgetPayload, createEmptyData, WidgetPayload } from '../model/Models';

const STORE_NAME = 'shiwuji_store';
const DATA_KEY = 'app_data_v1';
const FORM_RECORDS_KEY = 'widget_forms_v1';

interface FormRecord {
  id: string;
  isWide: boolean;
}

export class DataStore {
  private static getPrefs(context: common.Context): preferences.Preferences | null {
    try {
      return preferences.getPreferencesSync(context, { name: STORE_NAME });
    } catch (_e) {
      return null;
    }
  }

  static loadData(context: common.Context): AppData {
    const prefs = DataStore.getPrefs(context);
    if (!prefs) {
      throw new Error('无法打开本机数据');
    }
    const raw = prefs.getSync(DATA_KEY, '');
    if (raw === '') {
      return createEmptyData(true, 'system');
    }
    if (typeof raw === 'string') {
      const parsed = JSON.parse(raw) as AppData;
      if (parsed && Array.isArray(parsed.items) && Array.isArray(parsed.subs) && Array.isArray(parsed.fresh)) {
        return parsed;
      }
    }
    throw new Error('本机数据格式无效');
  }

  static registerForm(context: common.Context, formId: string, isWide: boolean): void {
    try {
      const prefs = DataStore.getPrefs(context);
      if (!prefs) {
        return;
      }
      const list = DataStore.getForms(prefs).filter((f: FormRecord) => f.id !== formId);
      list.push({ id: formId, isWide });
      prefs.putSync(FORM_RECORDS_KEY, JSON.stringify(list));
      prefs.flush().catch(() => {});
    } catch (_e) {}
  }

  static isFormWide(context: common.Context, formId: string): boolean {
    try {
      const prefs = DataStore.getPrefs(context);
      if (!prefs) {
        return false;
      }
      const found = DataStore.getForms(prefs).find((f: FormRecord) => f.id === formId);
      return found ? found.isWide : false;
    } catch (_e) {
      return false;
    }
  }

  static unregisterFormId(context: common.Context, formId: string): void {
    try {
      const prefs = DataStore.getPrefs(context);
      if (!prefs) {
        return;
      }
      const list = DataStore.getForms(prefs).filter((f: FormRecord) => f.id !== formId);
      prefs.putSync(FORM_RECORDS_KEY, JSON.stringify(list));
      prefs.flush().catch(() => {});
    } catch (_e) {}
  }

  private static getForms(prefs: preferences.Preferences): FormRecord[] {
    try {
      const raw = prefs.getSync(FORM_RECORDS_KEY, '[]') as string;
      const arr = JSON.parse(raw) as FormRecord[];
      return Array.isArray(arr) ? arr : [];
    } catch (_e) {
      return [];
    }
  }

  static refreshAllWidgets(context: common.Context, data?: AppData): void {
    try {
      const prefs = DataStore.getPrefs(context);
      if (!prefs) {
        return;
      }
      const list = DataStore.getForms(prefs);
      if (list.length === 0) {
        return;
      }
      const current = data ? data : DataStore.loadData(context);
      for (let i = 0; i < list.length; i++) {
        const payload: WidgetPayload = buildWidgetPayload(current, list[i].isWide);
        const binding = formBindingData.createFormBindingData(payload);
        formProvider.updateForm(list[i].id, binding).catch(() => {});
      }
    } catch (_e) {}
  }

  static async replaceData(context: common.Context, data: AppData): Promise<void> {
    const prefs = DataStore.getPrefs(context);
    if (!prefs) {
      throw new Error('无法打开本机数据');
    }
    const previous = prefs.getSync(DATA_KEY, '') as string;
    try {
      prefs.putSync(DATA_KEY, JSON.stringify(data));
      await prefs.flush();
    } catch (_e) {
      prefs.putSync(DATA_KEY, previous);
      await prefs.flush();
      throw new Error('无法保存备份数据');
    }
    DataStore.refreshAllWidgets(context, data);
  }
}
