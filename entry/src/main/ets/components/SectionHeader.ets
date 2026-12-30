import { AppColors } from '../theme/Theme';

@Component
export struct SectionHeader {
  title: string = '';
  @Prop showPlay: boolean = false;
  @Prop showRefresh: boolean = false;
  onPlay: () => void = () => {};
  onRefresh: () => void = () => {};

  build() {
    Row() {
      Text(this.title)
        .fontSize(25)
        .fontWeight(FontWeight.Bold)
        .fontColor(AppColors.text)
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
      if (this.showPlay) {
        Row() {
          Image($r('app.media.ic_play_arrow'))
            .width(18)
            .height(18)
            .fillColor('#FFFFFF')
        }
        .width(38)
        .height(38)
        .borderRadius(19)
        .backgroundColor(AppColors.primary)
        .justifyContent(FlexAlign.Center)
        .alignItems(VerticalAlign.Center)
        .margin({ left: 12 })
        .onClick(() => {
          this.onPlay();
        })
      }
      Blank()
      if (this.showRefresh) {
        Row() {
          Image($r('app.media.ic_refresh'))
            .width(18)
            .height(18)
            .fillColor(AppColors.textSecondary)
        }
        .width(38)
        .height(38)
        .borderRadius(19)
        .backgroundColor(AppColors.surface)
        .justifyContent(FlexAlign.Center)
        .alignItems(VerticalAlign.Center)
        .shadow({ radius: 10, color: '#12000000', offsetX: 0, offsetY: 2 })
        .onClick(() => {
          this.onRefresh();
        })
      }
    }
    .width('100%')
    .padding({ left: 20, right: 20 })
    .margin({ top: 22, bottom: 8 })
    .alignItems(VerticalAlign.Center)
  }
}
