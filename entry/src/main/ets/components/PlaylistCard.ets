import { Playlist, emptyPlaylist } from '../model/Models';
import { formatCount, imageUrl } from '../util/Format';

@Component
export struct PlaylistCard {
  playlist: Playlist = emptyPlaylist();
  onTap: (playlist: Playlist) => void = (playlist: Playlist) => {};

  build() {
    Column() {
      Image(imageUrl(this.playlist.cover, 400))
        .width('100%')
        .aspectRatio(1)
        .borderRadius(14)
        .objectFit(ImageFit.Cover)
        .backgroundColor('#F4E7ED')
      Text(this.playlist.name)
        .fontSize(13)
        .fontColor('#2B2226')
        .fontWeight(FontWeight.Medium)
        .maxLines(2)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .margin({ top: 8 })
        .width('100%')
      Row() {
        Text('▷ ' + formatCount(this.playlist.playCount))
          .fontSize(11)
          .fontColor('#B5A6AC')
        if (this.playlist.author.length > 0) {
          Text(' · ' + this.playlist.author)
            .fontSize(11)
            .fontColor('#B5A6AC')
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .layoutWeight(1)
        }
      }
      .width('100%')
      .margin({ top: 4 })
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
    .onClick(() => {
      this.onTap(this.playlist);
    })
  }
}

