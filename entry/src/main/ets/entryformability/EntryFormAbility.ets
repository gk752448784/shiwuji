import { formBindingData, FormExtensionAbility, formInfo, formProvider } from '@kit.FormKit';
import { Want } from '@kit.AbilityKit';
import { buildWidgetPayload, createEmptyData } from '../model/Models';
import { DataStore } from '../storage/DataStore';

export default class EntryFormAbility extends FormExtensionAbility {
  onAddForm(want: Want): formBindingData.FormBindingData {
    const formId = want.parameters ? (want.parameters[formInfo.FormParam.IDENTITY_KEY] as string) : '';
    const dim = want.parameters ? Number(want.parameters[formInfo.FormParam.DIMENSION_KEY]) : 2;
    const isWide = dim >= 3;
    if (formId && formId.length > 0) {
      DataStore.registerForm(this.context, formId, isWide);
    }
    try {
      return formBindingData.createFormBindingData(buildWidgetPayload(DataStore.loadData(this.context), isWide));
    } catch (_e) {
      return formBindingData.createFormBindingData(buildWidgetPayload(createEmptyData(), isWide));
    }
  }

  onUpdateForm(formId: string): void {
    try {
      const data = DataStore.loadData(this.context);
      const isWide = DataStore.isFormWide(this.context, formId);
      const binding = formBindingData.createFormBindingData(buildWidgetPayload(data, isWide));
      formProvider.updateForm(formId, binding).catch(() => {});
    } catch (_e) {}
  }

  onRemoveForm(formId: string): void {
    DataStore.unregisterFormId(this.context, formId);
  }

  onAcquireFormState(_want: Want): formInfo.FormState {
    return formInfo.FormState.READY;
  }
}
