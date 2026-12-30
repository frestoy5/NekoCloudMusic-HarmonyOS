import { window } from '@kit.ArkUI';
import { common, ConfigurationConstant } from '@kit.AbilityKit';
import { BusinessError } from '@kit.BasicServicesKit';

function apply(win: window.Window, barColor: string, contentColor: string): void {
  win.setWindowSystemBarProperties({
    statusBarColor: barColor,
    statusBarContentColor: contentColor,
    navigationBarColor: barColor,
    navigationBarContentColor: contentColor
  }).catch((err: BusinessError) => {
    console.error('Failed to set system bars: ' + err.message);
  });
}

/** 全屏播放器是固定的深色媒体页面，状态栏/导航条跟随改成深色白字。 */
export function enterPlayerBars(context: common.UIAbilityContext): void {
  window.getLastWindow(context).then((win: window.Window) => {
    apply(win, '#17171A', '#FFFFFF');
  }).catch((err: BusinessError) => {
    console.error('Failed to get window: ' + err.message);
  });
}

/** 离开播放器后恢复为当前深浅模式对应的应用底色。 */
export function restoreAppBars(context: common.UIAbilityContext): void {
  const dark: boolean = context.config.colorMode === ConfigurationConstant.ColorMode.COLOR_MODE_DARK;
  window.getLastWindow(context).then((win: window.Window) => {
    apply(win, dark ? '#121214' : '#F1F1F2', dark ? '#F2F2F4' : '#111318');
  }).catch((err: BusinessError) => {
    console.error('Failed to get window: ' + err.message);
  });
}
