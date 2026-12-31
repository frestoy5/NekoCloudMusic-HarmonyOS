import { Song } from '../model/Models';
import { PlayerController } from '../player/PlayerController';
import { C_FILL_SOFT, C_TEXT } from '../theme/Theme';
import { I_PLAY } from '../theme/Icons';
import { IconGlyph } from './IconGlyph';

/** 分区标题右侧的「播放全部」胶囊钮（Android 版 PlayAllButton 同款）。 */
@Component
export struct PlayAllButton {
  songs: Song[] = [];

  private playAll(): void {
    if (this.songs.length === 0) {
      return;
    }
    PlayerController.get().setQueue(this.songs, 0);
    AppStorage.setOrCreate<boolean>('showPlayer', true);
  }

  build() {
    Row({ space: 5 }) {
      IconGlyph({ symbol: I_PLAY, iconSize: 13, color: C_TEXT })
      Text('播放全部')
        .fontSize(12)
        .fontColor(C_TEXT)
    }
    .height(30)
    .padding({ left: 12, right: 12 })
    .backgroundColor(C_FILL_SOFT)
    .borderRadius(15)
    .alignItems(VerticalAlign.Center)
    .onClick(() => {
      this.playAll();
    })
  }
}
