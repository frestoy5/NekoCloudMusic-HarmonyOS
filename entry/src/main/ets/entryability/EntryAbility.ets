import { AbilityConstant, Configuration, ConfigurationConstant, UIAbility, Want } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { window } from '@kit.ArkUI';
import { BusinessError } from '@kit.BasicServicesKit';
import { AppStore } from '../store/AppStore';
import { PlayerController } from '../player/PlayerController';
import { applyThemeMode } from '../util/Appearance';

const TAG: string = 'NekoMusicA';

export default class EntryAbility extends UIAbility {
  private mainWindow: window.Window | null = null;

  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    hilog.info(0x0000, TAG, 'Ability onCreate');
    AppStore.setDefaults();
    AppStore.init(this.context).then(() => {
      applyThemeMode(this.context, AppStore.getThemeMode());
    }).catch((err: Error) => {
      hilog.error(0x0000, TAG, 'Failed to initialize store: %{public}s', err.message);
    });
    PlayerController.get().init(this.context);
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    const mainWindow = windowStage.getMainWindowSync();
    this.mainWindow = mainWindow;
    this.applySystemBars(this.context.config.colorMode);
    windowStage.loadContent('pages/Index', (err) => {
      if (err.code) {
        hilog.error(0x0000, TAG, 'Failed to load the content: %{public}s', JSON.stringify(err));
        return;
      }
      hilog.info(0x0000, TAG, 'Content loaded');
    });
  }

  onConfigurationUpdate(newConfig: Configuration): void {
    this.applySystemBars(newConfig.colorMode);
  }

  private applySystemBars(colorMode?: ConfigurationConstant.ColorMode): void {
    const dark: boolean = colorMode === ConfigurationConstant.ColorMode.COLOR_MODE_DARK;
    const bg: string = dark ? '#121214' : '#F1F1F2';
    const content: string = dark ? '#F2F2F4' : '#111318';
    const mainWindow: window.Window | null = this.mainWindow;
    if (mainWindow === null) {
      return;
    }
    mainWindow.setWindowSystemBarProperties({
      statusBarColor: bg,
      statusBarContentColor: content,
      navigationBarColor: bg,
      navigationBarContentColor: content
    }).catch((err: BusinessError) => {
      hilog.warn(0x0000, TAG, 'Failed to set system bar properties: %{public}s', err.message);
    });
  }

  onDestroy(): void {
    hilog.info(0x0000, TAG, 'Ability onDestroy');
    PlayerController.get().release();
  }
}
