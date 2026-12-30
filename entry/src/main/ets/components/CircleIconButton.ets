import { AppColors } from '../theme/Theme';

@Component
export struct CircleIconButton {
  @Prop icon: Resource;
  @Prop iconColor: string = AppColors.text;
  @Prop bgColor: string = AppColors.surface;
  @Prop buttonSize: number = 44;
  @Prop iconSize: number = 22;
  @Prop withShadow: boolean = true;
  onTap: () => void = () => {};

  build() {
    Button() {
      Image(this.icon)
        .width(this.iconSize)
        .height(this.iconSize)
        .fillColor(this.iconColor)
    }
    .type(ButtonType.Circle)
    .width(this.buttonSize)
    .height(this.buttonSize)
    .padding(0)
    .backgroundColor(this.bgColor)
    .shadow({
      radius: this.withShadow ? 14 : 0,
      color: '#14000000',
      offsetX: 0,
      offsetY: 4
    })
    .onClick(() => {
      this.onTap();
    })
  }
}
