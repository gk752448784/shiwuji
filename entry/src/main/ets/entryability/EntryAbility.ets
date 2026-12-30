import { AbilityConstant, Configuration, ConfigurationConstant, UIAbility, Want } from '@kit.AbilityKit';
import { window } from '@kit.ArkUI';

interface WidgetRouteParams {
  from?: string;
  kind?: string;
  id?: number;
}

export default class EntryAbility extends UIAbility {
  onCreate(want: Want, _launchParam: AbilityConstant.LaunchParam): void {
    const isDark = this.context.config.colorMode === ConfigurationConstant.ColorMode.COLOR_MODE_DARK;
    AppStorage.setOrCreate<boolean>('systemIsDark', isDark);
    AppStorage.setOrCreate<number>('topAvoidVp', 38);
    AppStorage.setOrCreate<number>('bottomAvoidVp', 20);
    AppStorage.setOrCreate<number>('foregroundTick', 0);
    AppStorage.setOrCreate<string>('widgetRoute', '');
    this.receiveWidgetRoute(want);
  }

  onNewWant(want: Want, _launchParam: AbilityConstant.LaunchParam): void {
    this.receiveWidgetRoute(want);
  }

  private receiveWidgetRoute(want: Want): void {
    try {
      const raw = want.parameters?.params;
      if (!raw) {
        return;
      }
      const params = JSON.parse(typeof raw === 'string' ? raw : JSON.stringify(raw)) as WidgetRouteParams;
      const id = params?.id;
      if (params?.from === 'widget' && (params.kind === 'fresh' || params.kind === 'sub') &&
        id !== undefined && Number.isSafeInteger(id) && id >= 0) {
        AppStorage.setOrCreate<string>('widgetRoute', `${params.kind}:${id}`);
      }
    } catch (_e) {}
  }

  onForeground(): void {
    const prev = AppStorage.get<number>('foregroundTick');
    AppStorage.setOrCreate<number>('foregroundTick', (prev !== undefined ? prev : 0) + 1);
  }

  onConfigurationUpdate(newConfig: Configuration): void {
    const isDark = newConfig.colorMode === ConfigurationConstant.ColorMode.COLOR_MODE_DARK;
    AppStorage.setOrCreate<boolean>('systemIsDark', isDark);
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    windowStage.loadContent('pages/Index', (err) => {
      if (err && err.code) {
        return;
      }
      try {
        const win = windowStage.getMainWindowSync();
        const uiCtx = win.getUIContext();
        AppStorage.setOrCreate<window.Window>('mainWindow', win);
        win.setWindowLayoutFullScreen(true).catch(() => {});
        const sysArea = win.getWindowAvoidArea(window.AvoidAreaType.TYPE_SYSTEM);
        const navArea = win.getWindowAvoidArea(window.AvoidAreaType.TYPE_NAVIGATION_INDICATOR);
        AppStorage.setOrCreate<number>('topAvoidVp', Math.max(24, uiCtx.px2vp(sysArea.topRect.height)));
        AppStorage.setOrCreate<number>('bottomAvoidVp', Math.max(12, uiCtx.px2vp(navArea.bottomRect.height)));
        win.on('avoidAreaChange', (data) => {
          if (data.type === window.AvoidAreaType.TYPE_SYSTEM) {
            AppStorage.setOrCreate<number>('topAvoidVp', Math.max(24, uiCtx.px2vp(data.area.topRect.height)));
          } else if (data.type === window.AvoidAreaType.TYPE_NAVIGATION_INDICATOR) {
            AppStorage.setOrCreate<number>('bottomAvoidVp', Math.max(12, uiCtx.px2vp(data.area.bottomRect.height)));
          }
        });
      } catch (_e) {}
    });
  }
}
