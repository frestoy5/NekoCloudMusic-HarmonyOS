import { C_ICON } from '../theme/Theme';

/** 系统符号图标。使用 SymbolGlyph，图形由 HarmonyOS 符号字体提供。 */
@Component
export struct IconGlyph {
  @Prop symbol: Resource;
  @Prop iconSize: number = 22;
  @Prop color: ResourceColor = C_ICON;
  @Prop weight: FontWeight = FontWeight.Medium;

  build() {
    SymbolGlyph(this.symbol)
      .fontSize(this.iconSize)
      .fontColor([this.color])
      .fontWeight(this.weight)
      .constraintSize({ minWidth: this.iconSize, minHeight: this.iconSize })
      .flexShrink(0)
      .renderingStrategy(SymbolRenderingStrategy.SINGLE)
  }
}

