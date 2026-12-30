import { Playlist, emptyPlaylist } from '../model/Models';
import { formatCount, imageUrl } from '../util/Format';
import { AppColors } from '../theme/Theme';

@Component
export struct PlaylistCard {
  playlist: Playlist = emptyPlaylist();
  @Prop cardWidth: number = 152;
  @Prop fill: boolean = false;
  onTap: (playlist: Playlist) => void = (playlist: Playlist) => {};

  build() {
    Column() {
      Stack({ alignContent: Alignment.BottomStart }) {
        Image(imageUrl(this.playlist.cover, 500))
          .width('100%')
          .height('100%')
          .objectFit(ImageFit.Cover)
          .backgroundColor(AppColors.surfaceAlt)
        Row()
          .width('100%')
          .height('100%')
          .linearGradient({
            angle: 180,
            colors: [
              ['#00000000', 0.55],
              ['#66000000', 1.0]
            ]
          })
        if (this.playlist.playCount > 0) {
          Row() {
            Image($r('app.media.ic_play_arrow'))
              .width(14)
              .height(14)
              .fillColor('#FFFFFF')
            Text(formatCount(this.playlist.playCount))
              .fontSize(12)
              .fontColor('#FFFFFF')
              .margin({ left: 3 })
          }
          .padding({ left: 8, right: 8, top: 4, bottom: 4 })
          .margin({ left: 8, bottom: 8 })
          .alignItems(VerticalAlign.Center)
        }
      }
      .width('100%')
      .aspectRatio(1)
      .borderRadius(18)
      .clip(true)
      .backgroundColor(AppColors.surfaceAlt)

      Text(this.playlist.name)
        .fontSize(15)
        .fontWeight(FontWeight.Medium)
        .fontColor(AppColors.text)
        .maxLines(2)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .width('100%')
        .margin({ top: 8 })
    }
    .width(this.fill ? '100%' : this.cardWidth)
    .alignItems(HorizontalAlign.Start)
    .onClick(() => {
      this.onTap(this.playlist);
    })
  }
}
