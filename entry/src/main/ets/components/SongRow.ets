import { Song, emptySong } from '../model/Models';
import { imageUrl } from '../util/Format';
import { C_DIVIDER, C_FILL_SOFT, C_RED, C_TEXT, C_TEXT_SUB, C_TEXT_WEAK, F_ITEM, F_SUB, R_COVER } from '../theme/Theme';
import { I_HEART, I_HEART_FILL } from '../theme/Icons';
import { IconGlyph } from './IconGlyph';
import { curves } from '@kit.ArkUI';

/** 列表歌曲行：封面 + 歌名/歌手 + 收藏。行高 70，封面 48。 */
@Component
export struct SongRow {
  song: Song = emptySong();
  @Prop favorite: boolean = false;
  @Prop showDivider: boolean = true;
  @Prop showFavorite: boolean = true;
  /** 非空时在歌名后显示平台标签（聚合搜索/跨源列表用）。 */
  @Prop sourceTag: string = '';
  /** 正在播放指示（当前曲目变主色 + 音量符号）。 */
  @Prop playing: boolean = false;
  /** 右侧侧滑操作开关（收藏 / 删除），列表按需打开。 */
  @Prop swipeFavorite: boolean = false;
  @Prop swipeDelete: boolean = false;
  onTap: (song: Song) => void = (song: Song) => {};
  onFavorite: (song: Song) => void = (song: Song) => {};
  onSwipeFavorite: () => void = () => {};
  onSwipeDelete: () => void = () => {};
  onLongPress: () => void = () => {};

  build() {
    Column() {
      Row({ space: 11 }) {
        Image(imageUrl(this.song.cover, 160))
          .width(48)
          .height(48)
          .borderRadius(R_COVER)
          .objectFit(ImageFit.Cover)
          .backgroundColor(C_FILL_SOFT)
        Column({ space: 4 }) {
          Row({ space: 6 }) {
            Text(this.song.name)
              .fontSize(F_ITEM)
              .fontColor(C_TEXT)
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .layoutWeight(1)
            if (this.sourceTag.length > 0) {
              Text(this.sourceTag)
                .fontSize(10)
                .fontColor(C_TEXT_SUB)
                .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                .backgroundColor(C_FILL_SOFT)
                .borderRadius(6)
                .flexShrink(0)
            }
          }
          .width('100%')
          .alignItems(VerticalAlign.Center)
          Text(this.song.artist)
            .fontSize(F_SUB)
            .fontColor(C_TEXT_WEAK)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .width('100%')
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)
        if (this.showFavorite) {
          IconGlyph({
            symbol: this.favorite ? I_HEART_FILL : I_HEART,
            iconSize: 21,
            color: this.favorite ? C_RED : C_TEXT_WEAK,
            replaceEffect: true
          })
            .padding({ left: 8, top: 8, bottom: 8, right: 4 })
            .onClick(() => {
              this.onFavorite(this.song);
            })
        }
      }
      .width('100%')
      .height(70)
      .padding({ left: 16, right: 12 })
      .alignItems(VerticalAlign.Center)
      .stateStyles({
        pressed: {
          .backgroundColor(C_FILL_SOFT)
        }
      })
      .animation({ duration: 120, curve: Curve.EaseOut })
      .gesture(LongPressGesture({ repeat: false })
        .onAction(() => {
          this.onLongPress();
        }))
      .onClick(() => {
        this.onTap(this.song);
      })
      if (this.showDivider) {
        Divider()
          .strokeWidth(0.6)
          .color(C_DIVIDER)
          .margin({ left: 75 })
      }
    }
    .width('100%')
  }
}
