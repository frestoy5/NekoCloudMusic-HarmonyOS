import { Song, emptySong } from '../model/Models';
import { formatDuration, imageUrl } from '../util/Format';

@Component
export struct SongRow {
  song: Song = emptySong();
  index: number = 0;
  @Prop showIndex: boolean = true;
  @Prop favorite: boolean = false;
  onTap: (song: Song) => void = (song: Song) => {};
  onFavorite: (song: Song) => void = (song: Song) => {};

  build() {
    Row() {
      if (this.showIndex) {
        Text((this.index + 1).toString())
          .fontSize(13)
          .fontColor('#B5A6AC')
          .width(28)
          .textAlign(TextAlign.Center)
      }
      Image(imageUrl(this.song.cover, 120))
        .width(48)
        .height(48)
        .borderRadius(10)
        .objectFit(ImageFit.Cover)
        .backgroundColor('#F4E7ED')
      Column() {
        Row() {
          Text(this.song.name)
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor('#2B2226')
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .layoutWeight(1)
          if (this.song.vip) {
            Text('VIP')
              .fontSize(9)
              .fontColor('#B07A16')
              .backgroundColor('#FFF0CE')
              .borderRadius(3)
              .padding({ left: 4, right: 4, top: 1, bottom: 1 })
              .margin({ left: 6 })
          }
        }
        .width('100%')
        Row() {
          Text(this.song.albumName.length > 0 ? this.song.artist + ' · ' + this.song.albumName : this.song.artist)
            .fontSize(12)
            .fontColor('#9A8C91')
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .layoutWeight(1)
          Text(formatDuration(this.song.durationMs))
            .fontSize(11)
            .fontColor('#B5A6AC')
            .margin({ left: 8 })
        }
        .width('100%')
        .margin({ top: 4 })
      }
      .layoutWeight(1)
      .margin({ left: 12 })
      .alignItems(HorizontalAlign.Start)
      Text(this.favorite ? '♥' : '♡')
        .fontSize(20)
        .fontColor(this.favorite ? '#E4557A' : '#CDBFC5')
        .padding(8)
        .onClick(() => {
          this.onFavorite(this.song);
        })
    }
    .width('100%')
    .padding({ left: 14, right: 6, top: 7, bottom: 7 })
    .alignItems(VerticalAlign.Center)
    .onClick(() => {
      this.onTap(this.song);
    })
  }
}

