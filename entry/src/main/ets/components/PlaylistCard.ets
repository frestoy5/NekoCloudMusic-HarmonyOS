import { Playlist, emptyPlaylist } from '../model/Models';
import { formatCount, imageUrl } from '../util/Format';
import { C_FILL_SOFT, C_TEXT, F_SUB } from '../theme/Theme';
import { I_PLAY } from '../theme/Icons';
import { IconGlyph } from './IconGlyph';
import { curves } from '@kit.ArkUI';
import { fadeAppear } from '../theme/Motion';

@Component
export struct PlaylistCard {
  playlist: Playlist = emptyPlaylist();
  @Prop cardWidth: number = 132;
  @Prop fill: boolean = false;
  onTap: (playlist: Playlist) => void = (playlist: Playlist) => {};

  build() {
    Column() {
      Stack({ alignContent: Alignment.BottomStart }) {
        Image(imageUrl(this.playlist.cover, 400))
          .width('100%')
          .height('100%')
          .objectFit(ImageFit.Cover)
          .backgroundColor(C_FILL_SOFT)
        Row()
          .width('100%')
          .height('100%')
          .linearGradient({
            angle: 180,
            colors: [['#00000000', 0.55], ['#80000000', 1.0]]
          })
        if (this.playlist.playCount > 0) {
          Row({ space: 3 }) {
            IconGlyph({ symbol: I_PLAY, iconSize: 11, color: '#FFFFFF' })
            Text(formatCount(this.playlist.playCount))
              .fontSize(F_SUB)
              .fontColor('#FFFFFF')
          }
          .padding({ left: 8, right: 6, bottom: 7 })
          .alignItems(VerticalAlign.Center)
        }
      }
      .width('100%')
      .aspectRatio(1)
      .borderRadius(14)
      .clip(true)

      Text(this.playlist.name)
        .fontSize(14)
        .fontColor(C_TEXT)
        .maxLines(2)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .margin({ top: 7 })
        .width('100%')
        .textAlign(TextAlign.Start)
    }
    .width(this.fill ? '100%' : this.cardWidth)
    .stateStyles({
      pressed: {
        .opacity(0.82)
        .scale({ x: 0.97, y: 0.97 })
      }
    })
    .animation({ duration: 140, curve: curves.springMotion(0.35, 0.85) })
    .transition(fadeAppear())
    .onClick(() => {
      this.onTap(this.playlist);
    })
  }
}
