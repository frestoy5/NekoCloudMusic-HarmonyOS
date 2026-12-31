import { display } from '@kit.ArkUI';

/** 宽屏适配（lxmusic Layout.ets 同口径，API12 版）：
 *  ≥600vp 视为宽屏，内容列收成居中一列，避免列表从屏幕左拉到右。 */
export const BP_MEDIUM_VP: number = 600;
export const CONTENT_MAX_WIDTH_VP: number = 720;

/** 当前窗口宽（vp）。display.width 是物理像素，densityPixels 是「1vp = 多少 px」，
 *  所以 vp = px / densityPixels，不要再用 160 去算（那是 dpi 换算，会差一整个数量级）。 */
export function windowWidthVp(): number {
  try {
    const d: display.Display = display.getDefaultDisplaySync();
    const density: number = d.densityPixels;
    if (density <= 0) {
      return 0;
    }
    return d.width / density;
  } catch (err) {
    return 0;
  }
}

export function isWideWindow(): boolean {
  const width: number = windowWidthVp();
  // 读不到宽度（0）时按窄屏处理，绝不误收窄内容列
  return width >= BP_MEDIUM_VP;
}

/** 内容列宽度：手机不限宽（'100%'），宽屏给固定上限。 */
export function contentWidth(): Length {
  return isWideWindow() ? CONTENT_MAX_WIDTH_VP : '100%';
}
