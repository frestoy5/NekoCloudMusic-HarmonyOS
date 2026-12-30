import { imageUrl } from '../util/Format';
import { AppColors } from '../theme/Theme';

@Component
export struct FeatureCard {
  label: string = '';
  title: string = '';
  subtitle: string = '';
  cover: string = '';
  bgColor: string = AppColors.blue;
  icon: Resource = $r('app.media.ic_music_note');
  onTap: () => void = () => {};

  build() {
    Stack() {
      Row()
        .width('100%')
        .height('100%')
        .backgroundColor(this.bgColor)
      if (this.cover.length > 0) {
        Image(imageUrl(this.cover, 600))
          .width('100%')
          .height('100%')
          .objectFit(ImageFit.Cover)
      }
      Row()
        .width('100%')
        .height('100%')
        .linearGradient({
          angle: 180,
          colors: [
            ['#00000000', 0.2],
            ['#26000000', 0.55],
            ['#CC000000', 1.0]
          ]
        })
      Column() {
        Row() {
          Image(this.icon)
            .width(18)
            .height(18)
            .fillColor('#FFFFFF')
          Text(this.label)
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor('#FFFFFF')
            .margin({ left: 6 })
        }
        .alignItems(VerticalAlign.Center)
        Blank()
        Row() {
          Column() {
            Text(this.title)
              .fontSize(26)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FFFFFF')
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
            Text(this.subtitle)
              .fontSize(13)
              .fontColor('#D9FFFFFF')
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .margin({ top: 4 })
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Start)
          Row() {
            Image($r('app.media.ic_play_arrow'))
              .width(22)
              .height(22)
              .fillColor(AppColors.chipSelected)
          }
          .width(48)
          .height(48)
          .borderRadius(24)
          .backgroundColor('#E6FFFFFF')
          .justifyContent(FlexAlign.Center)
          .alignItems(VerticalAlign.Center)
          .margin({ left: 10 })
        }
        .width('100%')
        .alignItems(VerticalAlign.Bottom)
      }
      .width('100%')
      .height('100%')
      .padding(18)
      .justifyContent(FlexAlign.SpaceBetween)
      .alignItems(HorizontalAlign.Start)
    }
    .width(260)
    .height(280)
    .borderRadius(28)
    .clip(true)
    .shadow({ radius: 18, color: '#1A000000', offsetX: 0, offsetY: 8 })
    .onClick(() => {
      this.onTap();
    })
  }
}
