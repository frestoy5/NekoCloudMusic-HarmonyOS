import { C_ICON } from '../theme/Theme';

/** 系统符号图标。使用 SymbolGlyph，图形由 HarmonyOS 符号字体提供。 */
@Component
export struct IconGlyph {
  @Prop symbol: Resource;
  @Prop iconSize: number = 22;
  @Prop color: ResourceColor = C_ICON;
  @Prop weight: FontWeight = FontWeight.Medium;
  /** 图标切换时用系统符号形变动效（播放/暂停、收藏/取消收藏等）。 */
  @Prop replaceEffect: boolean = false;

  build() {
    SymbolGlyph(this.symbol)
      .fontSize(this.iconSize)
      .fontColor([this.color])
      .fontWeight(this.weight)
      .constraintSize({ minWidth: this.iconSize, minHeight: this.iconSize })
      .flexShrink(0)
      .renderingStrategy(SymbolRenderingStrategy.SINGLE)
      .symbolEffect(new ReplaceSymbolEffect(EffectScope.LAYER), this.replaceEffect)
  }
}
