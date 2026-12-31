import { Song, emptySong } from '../model/Models';
import { imageUrl } from '../util/Format';
import { C_FILL_SOFT } from '../theme/Theme';
import { I_PLAY } from '../theme/Icons';
import { IconGlyph } from './IconGlyph';
import { curves } from '@kit.ArkUI';
import { fadeAppear } from '../theme/Motion';

/** 首页/历史用的方形封面卡：封面铺满 + 底部压暗 + 歌名/歌手 + 播放钮。 */
@Component
export struct SongCard {
  song: Song = emptySong();
  @Prop cardWidth: number = 148;
  onTap: () => void = () => {};

  build() {
    Stack({ alignContent: Alignment.BottomStart }) {
      Image(imageUrl(this.song.cover, 500))
        .width('100%')
        .height('100%')
        .objectFit(ImageFit.Cover)
        .backgroundColor(C_FILL_SOFT)
      Row()
        .width('100%')
        .height('100%')
        .linearGradient({
          angle: 180,
          colors: [['#00000000', 0.42], ['#26000000', 0.68], ['#B3000000', 1.0]]
        })
      Row() {
        Column({ space: 3 }) {
          Text(this.song.name)
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF')
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .width('100%')
          Text(this.song.artist)
            .fontSize(11)
            .fontColor('#CCFFFFFF')
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .width('100%')
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)
        Row() {
          IconGlyph({ symbol: I_PLAY, iconSize: 16, color: '#17171A' })
        }
        .width(36)
        .height(36)
        .borderRadius(18)
        .backgroundColor('#F2FFFFFF')
        .justifyContent(FlexAlign.Center)
        .alignItems(VerticalAlign.Center)
        .margin({ left: 8 })
      }
      .width('100%')
      .padding({ left: 12, right: 10, bottom: 10 })
      .alignItems(VerticalAlign.Bottom)
    }
    .width(this.cardWidth)
    .aspectRatio(0.92)
    .borderRadius(18)
    .clip(true)
    .stateStyles({
      pressed: {
        .opacity(0.82)
        .scale({ x: 0.97, y: 0.97 })
      }
    })
    .animation({ duration: 140, curve: curves.springMotion(0.35, 0.85) })
    .transition(fadeAppear())
    .onClick(() => {
      this.onTap();
    })
  }
}
