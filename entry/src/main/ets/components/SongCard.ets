import { Song, emptySong } from '../model/Models';
import { imageUrl } from '../util/Format';
import { C_FILL_SOFT } from '../theme/Theme';
import { I_PLAY } from '../theme/Icons';
import { IconGlyph } from './IconGlyph';
import { curves } from '@kit.ArkUI';
import { fadeAppear } from '../theme/Motion';

/**
 * 首页大封面卡（lxmusic 推荐歌曲同款）：
 * 封面铺满方形卡 + 底部压暗 + 左下歌名/歌手（白字）+ 右下白色圆形播放钮。
 * 卡片右滑一屏露两张半。
 */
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
          colors: [['#00000000', 0.35], ['#40000000', 0.62], ['#99000000', 1.0]]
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
            .fontSize(12)
            .fontColor('#D9FFFFFF')
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .width('100%')
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)
        Row() {
          IconGlyph({ symbol: I_PLAY, iconSize: 18, color: '#17171A' })
        }
        .width(44)
        .height(44)
        .borderRadius(22)
        .backgroundColor('#F2FFFFFF')
        .justifyContent(FlexAlign.Center)
        .alignItems(VerticalAlign.Center)
        .margin({ left: 8 })
        .onClick(() => {
          this.onTap();
        })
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
