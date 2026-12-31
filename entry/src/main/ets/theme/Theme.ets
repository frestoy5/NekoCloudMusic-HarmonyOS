/**
 * 视觉规范：浅灰底 + 纯白卡片 + 高饱和红强调色；底部导航、迷你播放器、
 * 全屏播放器使用悬浮的半透明玻璃层。颜色全部走资源 token，深色模式自动切换。
 *
 * 这套 token 与字号约定参考了 lxmusic-harmony（Apache-2.0）的 ui/Theme.ets。
 */

export const C_BG: Resource = $r('app.color.c_bg');
export const C_TOP_FADE: Resource = $r('app.color.c_top_fade');
export const C_TOP_FADE_END: Resource = $r('app.color.c_top_fade_end');
export const C_CARD: Resource = $r('app.color.c_card');
export const C_FILL_SOFT: Resource = $r('app.color.c_fill_soft');
export const C_FILL_SOFT_STRONG: Resource = $r('app.color.c_fill_soft_strong');
export const C_SEG_BG: Resource = $r('app.color.c_seg_bg');
export const C_DIVIDER: Resource = $r('app.color.c_divider');
export const C_TEXT: Resource = $r('app.color.c_text');
export const C_TEXT_SUB: Resource = $r('app.color.c_text_sub');
export const C_TEXT_WEAK: Resource = $r('app.color.c_text_weak');
export const C_ICON: Resource = $r('app.color.c_icon');
export const C_CHEVRON: Resource = $r('app.color.c_chevron');
export const C_SEG_UNSELECTED: Resource = $r('app.color.c_seg_unselected');
export const C_TAB_UNSELECTED: Resource = $r('app.color.c_tab_unselected');
export const C_RED: Resource = $r('app.color.c_red');
export const C_ON_ACCENT: Resource = $r('app.color.c_on_accent');
export const C_RED_TINT: Resource = $r('app.color.c_red_tint');
export const C_ICON_CIRCLE: Resource = $r('app.color.c_icon_circle');
export const C_RECORD_BUTTON: Resource = $r('app.color.c_record_button');
export const C_PRESSED: Resource = $r('app.color.c_pressed');
export const C_SLIDER_TRACK: Resource = $r('app.color.c_slider_track');
export const C_GLASS_FILL: Resource = $r('app.color.c_glass_fill');
export const C_GLASS_TINT: Resource = $r('app.color.c_glass_tint');
export const C_GLASS_EDGE: Resource = $r('app.color.c_glass_edge');
export const C_GLASS_SOLID: Resource = $r('app.color.c_glass_solid');
export const C_GLASS: Resource = $r('app.color.c_glass_mask');
export const C_GLASS_MASK_EDGE: Resource = $r('app.color.c_glass_mask_edge');
export const C_GLASS_DARK: Resource = $r('app.color.c_glass_on_media');
export const C_MASK_BOTTOM: Resource = $r('app.color.c_mask_bottom');
export const C_OVERLAY: Resource = $r('app.color.c_overlay');
export const C_ICON_BLUE: Resource = $r('app.color.c_icon_blue');
export const C_ICON_PURPLE: Resource = $r('app.color.c_icon_purple');
export const C_ICON_GREEN: Resource = $r('app.color.c_icon_green');
export const C_ICON_ORANGE: Resource = $r('app.color.c_icon_orange');
export const C_ICON_CORAL: Resource = $r('app.color.c_icon_coral');
export const C_ICON_ORANGE_TINT: Resource = $r('app.color.c_icon_orange_tint');
export const C_ERROR: Resource = $r('app.color.c_error');

export const R_PILL: number = 30;
export const R_CARD: number = 16;
export const R_COVER: number = 12;
export const F_TITLE: number = 29;
export const F_SECTION: number = 17;
export const F_ITEM: number = 16.5;
export const F_SUB: number = 12.5;
export const F_TAB: number = 10.5;

/** 兼容旧组件的语义色。新代码优先用上面的 C_*。 */
export class AppColors {
  static readonly bg: Resource = C_BG;
  static readonly surface: Resource = C_CARD;
  static readonly surfaceAlt: Resource = C_FILL_SOFT;
  static readonly skeleton: Resource = C_FILL_SOFT_STRONG;
  static readonly chipSelected: Resource = C_TEXT;
  static readonly text: Resource = C_TEXT;
  static readonly textSecondary: Resource = C_TEXT_SUB;
  static readonly textMuted: Resource = C_TEXT_WEAK;
  static readonly divider: Resource = C_DIVIDER;
  static readonly primary: Resource = C_RED;
  static readonly primarySoft: Resource = C_RED_TINT;
  static readonly amber: Resource = C_ICON_ORANGE;
  static readonly amberSoft: Resource = C_ICON_ORANGE_TINT;
  static readonly danger: Resource = C_ERROR;
  static readonly blue: Resource = C_ICON_BLUE;
  static readonly green: Resource = C_ICON_GREEN;
  static readonly overlay: Resource = C_OVERLAY;
  static readonly glass: Resource = C_GLASS;
}

export class AppInfo {
  static readonly version: string = '1.0.7';
  static readonly repoUrl: string = 'https://github.com/frestoy5/NekoCloudMusic-HarmonyOS';
}
