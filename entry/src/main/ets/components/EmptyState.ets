import { C_TEXT, C_TEXT_SUB, C_TEXT_WEAK } from '../theme/Theme';
import { IconGlyph } from './IconGlyph';

/** 统一空态：官方符号 + 主文案 + 「怎么才有内容」的副文案（照 lxmusic 的 EmptyState）。 */
@Component
export struct EmptyState {
  @Prop symbol: Resource;
  @Prop title: string = '';
  @Prop subtitle: string = '';
  @Prop actionText: string = '';
  onAction: () => void = () => {};

  build() {
    Column({ space: 10 }) {
      IconGlyph({ symbol: this.symbol, iconSize: 42, color: C_TEXT_WEAK })
      Text(this.title)
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor(C_TEXT)
        .textAlign(TextAlign.Center)
      if (this.subtitle.length > 0) {
        Text(this.subtitle)
          .fontSize(12.5)
          .fontColor(C_TEXT_SUB)
          .textAlign(TextAlign.Center)
          .width('82%')
      }
      if (this.actionText.length > 0) {
        Button(this.actionText)
          .height(38)
          .fontSize(14)
          .fontColor('#FFFFFF')
          .backgroundColor(C_TEXT)
          .borderRadius(19)
          .padding({ left: 21, right: 21 })
          .margin({ top: 6 })
          .onClick(() => {
            this.onAction();
          })
      }
    }
    .width('100%')
    .padding({ top: 48, bottom: 48 })
    .alignItems(HorizontalAlign.Center)
  }
}
