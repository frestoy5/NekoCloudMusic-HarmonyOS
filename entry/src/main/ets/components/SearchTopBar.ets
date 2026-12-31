import { C_BG, C_FILL_SOFT, C_TEXT, C_TEXT_SUB, C_ICON, F_TITLE } from '../theme/Theme';
import { I_REFRESH, I_SEARCH } from '../theme/Icons';
import { CircleIconButton } from './CircleIconButton';
import { IconGlyph } from './IconGlyph';

/** Android 版首页 / 曲库顶部的 contained search bar + 刷新按钮。 */
@Component
export struct SearchTopBar {
  onOpenSearch: () => void = () => {};
  onRefresh: () => void = () => {};

  build() {
    Row({ space: 10 }) {
      Row({ space: 8 }) {
        IconGlyph({ symbol: I_SEARCH, iconSize: 20, color: C_TEXT_SUB })
        Text('搜索歌曲、歌单、歌手')
          .fontSize(15)
          .fontColor(C_TEXT_SUB)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .layoutWeight(1)
      }
      .layoutWeight(1)
      .height(40)
      .padding({ left: 14, right: 12 })
      .backgroundColor(C_FILL_SOFT)
      .borderRadius(20)
      .alignItems(VerticalAlign.Center)
      .onClick(() => {
        this.onOpenSearch();
      })

      CircleIconButton({
        icon: I_REFRESH,
        iconSize: 19,
        buttonSize: 40,
        bgColor: '#1AFFFFFF',
        edgeColor: '#FFFFFF',
        iconColor: C_ICON,
        onTap: () => {
          this.onRefresh();
        }
      })
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 4, bottom: 4 })
    .alignItems(VerticalAlign.Center)
    .backgroundColor(C_BG)
  }
}
