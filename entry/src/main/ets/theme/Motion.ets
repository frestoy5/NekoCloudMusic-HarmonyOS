import { curves } from '@kit.ArkUI';

/** 对齐 Android MD3E 的页面转场、列表切换和按压动效。 */
export const PAGE_DURATION: number = 260;
export const TAB_DURATION: number = 220;
export const PRESS_DURATION: number = 140;

/** 页面 / 弹层进出：淡入 + 小幅横移（对应 Android 的 slideIn + fadeIn）。 */
export function pageAppear(): TransitionEffect {
  return TransitionEffect.asymmetric(
    TransitionEffect.OPACITY.combine(TransitionEffect.translate({ x: 24 }))
      .animation({ duration: PAGE_DURATION, curve: curves.springMotion(0.35, 0.9) }),
    TransitionEffect.OPACITY.combine(TransitionEffect.translate({ x: 16 }))
      .animation({ duration: 180, curve: Curve.EaseOut })
  );
}

/** 底部弹层：从下方淡入上滑（播放器、队列、账号页）。 */
export function sheetAppear(): TransitionEffect {
  return TransitionEffect.asymmetric(
    TransitionEffect.OPACITY.combine(TransitionEffect.translate({ y: 40 }))
      .animation({ duration: 280, curve: curves.springMotion(0.38, 0.92) }),
    TransitionEffect.OPACITY.combine(TransitionEffect.translate({ y: 28 }))
      .animation({ duration: 180, curve: Curve.EaseIn })
  );
}

/** 标签页内容切换：淡入 + 轻横移。 */
export function tabAppear(): TransitionEffect {
  return TransitionEffect.OPACITY.combine(TransitionEffect.translate({ x: 12 }))
    .animation({ duration: TAB_DURATION, curve: Curve.EaseOut });
}

/** 静态淡入（列表、空态、卡片）。 */
export function fadeAppear(): TransitionEffect {
  return TransitionEffect.OPACITY
    .animation({ duration: 220, curve: Curve.EaseOut });
}

export function pressCurve(): ICurve {
  return curves.springMotion(0.3, 0.85);
}
