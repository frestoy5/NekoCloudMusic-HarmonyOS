import { display } from '@kit.ArkUI';

/** 宽屏适配（lxmusic Layout.ets 同口径，API12 版）：
 *  ≥600vp 视为宽屏，内容列收成居中一列，避免列表从屏幕左拉到右。 */
export const BP_MEDIUM_VP: number = 600;
export const CONTENT_MAX_WIDTH_VP: number = 720;

export function windowWidthVp(): number {
  try {
    const d: display.Display = display.getDefaultDisplaySync();
    return d.width / (d.densityPixels / 160);
  } catch (err) {
    return 0;
  }
}

export function isWideWindow(): boolean {
  return windowWidthVp() >= BP_MEDIUM_VP;
}

/** 内容列宽度：手机不限宽（'100%'），宽屏给固定上限。 */
export function contentWidth(): Length {
  return isWideWindow() ? CONTENT_MAX_WIDTH_VP : '100%';
}
