import { C_TEXT, C_TEXT_SUB, C_TEXT_WEAK } from '../theme/Theme';
import { I_DYNAMIC } from '../theme/Icons';
import { IconGlyph } from './IconGlyph';

/** 动态页：Android 版这里接的是 B 站关注动态，当前只保留 UI 位置。 */
@Component
export struct DynamicsTab {
  build() {
    Column({ space: 12 }) {
      IconGlyph({ symbol: I_DYNAMIC, iconSize: 46, color: C_TEXT_WEAK })
      Text('关注动态')
        .fontSize(17)
        .fontWeight(FontWeight.Bold)
        .fontColor(C_TEXT)
      Text('B 站动态暂未接入，后续版本会在这里显示关注用户的投稿与直播')
        .fontSize(13)
        .fontColor(C_TEXT_SUB)
        .textAlign(TextAlign.Center)
        .width('76%')
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }
}
