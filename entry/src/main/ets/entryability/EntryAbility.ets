import { AbilityConstant, UIAbility, Want } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { window } from '@kit.ArkUI';
import { BusinessError } from '@kit.BasicServicesKit';
import { AppStore } from '../store/AppStore';
import { PlayerController } from '../player/PlayerController';

const TAG: string = 'YuefanBox';

export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    hilog.info(0x0000, TAG, 'Ability onCreate');
    AppStore.setDefaults();
    AppStore.init(this.context).catch((err: Error) => {
      hilog.error(0x0000, TAG, 'Failed to initialize store: %{public}s', err.message);
    });
    PlayerController.get().init(this.context);
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    const mainWindow = windowStage.getMainWindowSync();
    mainWindow.setWindowSystemBarProperties({
      statusBarColor: '#F2F3F5',
      statusBarContentColor: '#111318',
      navigationBarColor: '#F2F3F5',
      navigationBarContentColor: '#111318'
    }).catch((err: BusinessError) => {
      hilog.warn(0x0000, TAG, 'Failed to set system bar properties: %{public}s', err.message);
    });
    windowStage.loadContent('pages/Index', (err) => {
      if (err.code) {
        hilog.error(0x0000, TAG, 'Failed to load the content: %{public}s', JSON.stringify(err));
        return;
      }
      hilog.info(0x0000, TAG, 'Content loaded');
    });
  }

  onDestroy(): void {
    hilog.info(0x0000, TAG, 'Ability onDestroy');
    PlayerController.get().release();
  }
}
