import { Song, songKey } from '../model/Models';
import { SelectSession, SelectionAction } from '../store/Selection';
import { C_CARD, C_FILL_SOFT, C_ON_ACCENT, C_RED, C_TEXT, C_TEXT_SUB } from '../theme/Theme';
import { IconGlyph } from './IconGlyph';
import { I_CLOSE } from '../theme/Icons';

/**
 * 多选工具条（lxmusic SelectionActions 同款）：挂在底栏位置顶掉迷你播放条。
 * 「图标 + 文案」均分整条，红字为主操作。
 */
@Component
export struct SelectionBar {
  pool: Song[] = [];

  build() {
    Row() {
      Row({ space: 8 }) {
        IconGlyph({ symbol: I_CLOSE, iconSize: 16, color: C_TEXT })
        Text('已选 ' + SelectSession.count().toString() + ' 项')
          .fontSize(13)
          .fontColor(C_TEXT)
      }
      .padding({ left: 14, right: 10, top: 10, bottom: 10 })
      .onClick(() => {
        SelectSession.exit();
      })

      Blank()

      ForEach(SelectSession.actions(), (action: SelectionAction) => {
        Text(action.label)
          .fontSize(13)
          .fontWeight(action.primary ? FontWeight.Medium : FontWeight.Normal)
          .fontColor(action.primary ? C_RED : C_TEXT)
          .padding({ left: 12, right: 12, top: 10, bottom: 10 })
          .onClick(() => {
            SelectSession.runAction(action.id, this.pool);
          })
      }, (action: SelectionAction): string => action.id)
    }
    .width('100%')
    .height(60)
    .padding({ left: 10, right: 10 })
    .backgroundColor(C_CARD)
    .backgroundBlurStyle(BlurStyle.Regular)
    .borderRadius(30)
    .alignItems(VerticalAlign.Center)
    .margin({ left: 14, right: 14, bottom: 8 })
    .transition(TransitionEffect.OPACITY.animation({ duration: 180 }))
  }
}
