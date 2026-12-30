import { C_GLASS_EDGE, C_GLASS_FILL, C_ICON } from '../theme/Theme';
import { IconGlyph } from './IconGlyph';

/** 圆形图标按钮。顶栏用「10% 白底 + 1vp 描边」的配方，不用玻璃和阴影。 */
@Component
export struct CircleIconButton {
  @Prop icon: Resource;
  @Prop iconColor: ResourceColor = C_ICON;
  @Prop bgColor: ResourceColor = C_GLASS_FILL;
  @Prop edgeColor: ResourceColor = C_GLASS_EDGE;
  @Prop buttonSize: number = 40;
  @Prop iconSize: number = 20;
  @Prop withShadow: boolean = false;
  @Prop label: string = '';
  onTap: () => void = () => {};

  build() {
    Button({ type: ButtonType.Circle, stateEffect: true }) {
      IconGlyph({ symbol: this.icon, iconSize: this.iconSize, color: this.iconColor })
    }
    .width(this.buttonSize)
    .height(this.buttonSize)
    .padding(0)
    .backgroundColor(this.bgColor)
    .border({ width: 0.8, color: this.edgeColor })
    .onClick(() => {
      this.onTap();
    })
    .accessibilityText(this.label)
    .accessibilityLevel(this.label.length > 0 ? 'yes' : 'auto')
  }
}
