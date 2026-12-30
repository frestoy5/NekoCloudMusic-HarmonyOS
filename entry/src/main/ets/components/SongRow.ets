import { Song, emptySong } from '../model/Models';
import { imageUrl } from '../util/Format';
import { AppColors } from '../theme/Theme';

@Component
export struct SongRow {
  song: Song = emptySong();
  @Prop favorite: boolean = false;
  @Prop showDivider: boolean = true;
  @Prop showFavorite: boolean = true;
  onTap: (song: Song) => void = (song: Song) => {};
  onFavorite: (song: Song) => void = (song: Song) => {};

  build() {
    Column() {
      Row() {
        Image(imageUrl(this.song.cover, 160))
          .width(56)
          .height(56)
          .borderRadius(12)
          .objectFit(ImageFit.Cover)
          .backgroundColor(AppColors.surfaceAlt)
        Column() {
          Text(this.song.name)
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.text)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
          Row() {
            if (this.song.vip) {
              Text('VIP')
                .fontSize(10)
                .fontWeight(FontWeight.Medium)
                .fontColor(AppColors.amber)
                .backgroundColor(AppColors.amberSoft)
                .borderRadius(4)
                .padding({ left: 5, right: 5, top: 2, bottom: 2 })
                .margin({ right: 6 })
            }
            Text(this.song.artist)
              .fontSize(13)
              .fontColor(AppColors.textSecondary)
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .layoutWeight(1)
          }
          .width('100%')
          .margin({ top: 5 })
          .alignItems(VerticalAlign.Center)
        }
        .layoutWeight(1)
        .margin({ left: 12 })
        .alignItems(HorizontalAlign.Start)

        if (this.showFavorite) {
          Row() {
            Image(this.favorite ? $r('app.media.ic_favorite') : $r('app.media.ic_favorite_border'))
              .width(23)
              .height(23)
              .fillColor(this.favorite ? AppColors.primary : AppColors.textMuted)
          }
          .width(40)
          .height(40)
          .justifyContent(FlexAlign.Center)
          .alignItems(VerticalAlign.Center)
          .onClick(() => {
            this.onFavorite(this.song);
          })
        }
      }
      .width('100%')
      .padding({ left: 20, right: 12, top: 9, bottom: 9 })
      .alignItems(VerticalAlign.Center)
      .onClick(() => {
        this.onTap(this.song);
      })

      if (this.showDivider) {
        Divider()
          .strokeWidth(0.5)
          .color(AppColors.divider)
          .margin({ left: 88, right: 20 })
      }
    }
    .width('100%')
  }
}
