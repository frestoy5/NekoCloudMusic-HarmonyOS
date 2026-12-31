import { Song } from '../model/Models';
import { imageUrl } from '../util/Format';
import { PlayerController } from '../player/PlayerController';
import {
  C_GLASS,
  C_GLASS_MASK_EDGE,
  C_ICON,
  C_TEXT,
  C_TEXT_SUB
} from '../theme/Theme';
import { I_NEXT, I_PAUSE, I_PLAY, I_QUEUE } from '../theme/Icons';
import { IconGlyph } from './IconGlyph';
import { sheetAppear } from '../theme/Motion';

/** 悬浮玻璃迷你播放条：封面 + 歌名/歌手 + 播放 / 下一首 / 队列。 */
@Component
export struct MiniPlayer {
  @StorageLink('currentSong') currentSong: Song | null = null;
  @StorageLink('isPlaying') isPlaying: boolean = false;
  @StorageLink('loadingSong') loadingSong: boolean = false;
  @StorageLink('positionMs') positionMs: number = 0;
  @StorageLink('durationMs') durationMs: number = 0;

  private progressPercent(): string {
    if (this.durationMs <= 0) {
      return '0%';
    }
    const pct: number = Math.min(100, Math.max(0, this.positionMs / this.durationMs * 100));
    return pct.toString() + '%';
  }

  build() {
    if (this.currentSong !== null) {
      Row() {
        Row({ space: 9 }) {
          Stack({ alignContent: Alignment.Center }) {
            Image(imageUrl(this.currentSong.cover, 160))
              .width(40)
              .height(40)
              .borderRadius(20)
              .objectFit(ImageFit.Cover)
              .backgroundColor('#22FFFFFF')
            Progress({ value: this.durationMs > 0 ? this.positionMs : 0, total: this.durationMs > 0 ? this.durationMs : 1, type: ProgressType.Ring })
              .width(46)
              .height(46)
              .style({ strokeWidth: 2 })
              .color('#FFFFFF')
              .backgroundColor('#33FFFFFF')
          }
          .width(46)
          .height(46)
          Column({ space: 2 }) {
            Text(this.currentSong.name)
              .fontSize(13)
              .fontWeight(FontWeight.Medium)
              .fontColor(C_TEXT)
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .width('100%')
            Text(this.currentSong.artist)
              .fontSize(10.5)
              .fontColor(C_TEXT_SUB)
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .width('100%')
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Start)
        }
        .layoutWeight(1)
        .height('100%')
        .onClick(() => {
          AppStorage.setOrCreate<boolean>('showPlayer', true);
        })

        Row() {
          if (this.loadingSong) {
            LoadingProgress()
              .width(22)
              .height(22)
              .color(C_ICON)
          } else {
            IconGlyph({
              symbol: this.isPlaying ? I_PAUSE : I_PLAY,
              iconSize: 24,
              color: C_ICON,
              replaceEffect: true
            })
          }
        }
        .width(34)
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .alignItems(VerticalAlign.Center)
        .onClick(() => {
          PlayerController.get().toggle();
        })

        Row() {
          IconGlyph({ symbol: I_NEXT, iconSize: 20, color: C_ICON })
        }
        .width(34)
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .alignItems(VerticalAlign.Center)
        .onClick(() => {
          PlayerController.get().next(false);
        })

        Row() {
          IconGlyph({ symbol: I_QUEUE, iconSize: 22, color: C_ICON })
        }
        .width(36)
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .alignItems(VerticalAlign.Center)
        .onClick(() => {
          AppStorage.setOrCreate<boolean>('showQueue', true);
          AppStorage.setOrCreate<boolean>('showPlayer', true);
        })
      }
      .width('100%')
      .height(60)
      .padding({ left: 10, right: 6 })
      .alignItems(VerticalAlign.Center)
      .backgroundColor(C_GLASS)
      .backgroundBlurStyle(BlurStyle.Regular)
      .borderRadius(30)
      .border({ width: 0.8, color: C_GLASS_MASK_EDGE })
      .margin({ left: 14, right: 14, bottom: 8 })
      .clip(true)
      .transition(sheetAppear())
    }
  }
}
