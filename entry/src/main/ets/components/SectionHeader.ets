import { C_ON_ACCENT, C_RED, C_TEXT, F_SECTION } from '../theme/Theme';
import { I_PLAY, I_REFRESH } from '../theme/Icons';
import { IconGlyph } from './IconGlyph';

@Component
export struct SectionHeader {
  @Prop title: string = '';
  @Prop showPlay: boolean = false;
  @Prop showRefresh: boolean = false;
  @Prop actionText: string = '';
  onPlay: () => void = () => {};
  onRefresh: () => void = () => {};

  build() {
    Row() {
      Text(this.title)
        .fontSize(F_SECTION)
        .fontWeight(FontWeight.Bold)
        .fontColor(C_TEXT)
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
      if (this.showPlay) {
        Row() {
          IconGlyph({ symbol: I_PLAY, iconSize: 14, color: C_ON_ACCENT })
        }
        .width(28)
        .height(28)
        .borderRadius(14)
        .backgroundColor(C_RED)
        .justifyContent(FlexAlign.Center)
        .alignItems(VerticalAlign.Center)
        .margin({ left: 8 })
        .onClick(() => {
          this.onPlay();
        })
      }
      Blank()
      if (this.actionText.length > 0) {
        Text(this.actionText)
          .fontSize(13)
          .fontColor(C_RED)
          .padding({ left: 8, right: 2, top: 6, bottom: 6 })
          .onClick(() => {
            this.onRefresh();
          })
      } else if (this.showRefresh) {
        Row() {
          IconGlyph({ symbol: I_REFRESH, iconSize: 18, color: C_RED })
        }
        .width(32)
        .height(32)
        .justifyContent(FlexAlign.Center)
        .alignItems(VerticalAlign.Center)
        .onClick(() => {
          this.onRefresh();
        })
      }
    }
    .width('100%')
    .padding({ left: 16, right: 16 })
    .margin({ top: 20, bottom: 8 })
    .alignItems(VerticalAlign.Center)
  }
}
