import { common, ConfigurationConstant } from '@kit.AbilityKit';
import { AppStore } from '../store/AppStore';

/** 应用 Android 版的「跟随系统 / 浅色 / 深色」设置。 */
export function applyThemeMode(context: common.UIAbilityContext, mode: string): void {
  let colorMode: ConfigurationConstant.ColorMode = ConfigurationConstant.ColorMode.COLOR_MODE_NOT_SET;
  if (mode === 'light') {
    colorMode = ConfigurationConstant.ColorMode.COLOR_MODE_LIGHT;
  } else if (mode === 'dark') {
    colorMode = ConfigurationConstant.ColorMode.COLOR_MODE_DARK;
  }
  try {
    context.getApplicationContext().setColorMode(colorMode);
  } catch (err) {
    console.error('Failed to apply color mode: ' + JSON.stringify(err));
  }
}

export function themeModeLabel(mode: string): string {
  if (mode === 'light') {
    return '浅色';
  }
  if (mode === 'dark') {
    return '深色';
  }
  return '跟随系统';
}

export function nextThemeMode(mode: string): string {
  if (mode === 'system') {
    return 'light';
  }
  if (mode === 'light') {
    return 'dark';
  }
  return 'system';
}
