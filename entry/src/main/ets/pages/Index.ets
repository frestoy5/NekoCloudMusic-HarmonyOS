import { common } from '@kit.AbilityKit';
import { Playlist } from '../model/Models';
import { AppStore } from '../store/AppStore';
import { HomeTab } from '../components/HomeTab';
import { SearchTab } from '../components/SearchTab';
import { MineTab } from '../components/MineTab';
import { MiniPlayer } from '../components/MiniPlayer';
import { PlaylistPage } from './PlaylistPage';
import { PlayerPage } from './PlayerPage';
import { CookiePage } from './CookiePage';

@Entry
@Component
struct Index {
  @StorageLink('showPlayer') showPlayer: boolean = false;
  @State tab: number = 0;
  @State viewingPlaylist: Playlist | null = null;
  @State showCookie: boolean = false;

  aboutToAppear(): void {
    AppStore.setDefaults();
    const context: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;
    AppStore.init(context).catch((err: Error) => {
      console.error('Failed to initialize app: ' + err.message);
    });
  }

  onBackPress(): boolean {
    if (this.showPlayer) {
      AppStorage.setOrCreate<boolean>('showPlayer', false);
      return true;
    }
    if (this.showCookie) {
      this.showCookie = false;
      return true;
    }
    if (this.viewingPlaylist !== null) {
      this.viewingPlaylist = null;
      return true;
    }
    return false;
  }

  @Builder
  TabItem(index: number, icon: string, label: string) {
    Column() {
      Text(icon)
        .fontSize(20)
        .fontColor(this.tab === index ? '#E4557A' : '#A7989E')
      Text(label)
        .fontSize(10)
        .fontColor(this.tab === index ? '#E4557A' : '#A7989E')
        .margin({ top: 2 })
    }
    .layoutWeight(1)
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .onClick(() => {
      this.tab = index;
      this.viewingPlaylist = null;
    })
  }

  build() {
    Stack() {
      Column() {
        if (this.viewingPlaylist !== null) {
          PlaylistPage({
            playlist: this.viewingPlaylist as Playlist,
            onBack: (): void => {
              this.viewingPlaylist = null;
            }
          })
        } else {
          Column() {
            if (this.tab === 0) {
              HomeTab({
                onOpenPlaylist: (playlist: Playlist): void => {
                  this.viewingPlaylist = playlist;
                }
              })
            } else if (this.tab === 1) {
              SearchTab()
            } else {
              MineTab({
                onShowCookie: (): void => {
                  this.showCookie = true;
                },
                onOpenPlaylist: (playlist: Playlist): void => {
                  this.viewingPlaylist = playlist;
                }
              })
            }
          }
          .width('100%')
          .layoutWeight(1)

          Column() {
            MiniPlayer()
          }
          .width('100%')
          .padding({ left: 12, right: 12, bottom: 8 })

          Row() {
            this.TabItem(0, '⌂', '首页')
            this.TabItem(1, '⌕', '搜索')
            this.TabItem(2, '☺', '我的')
          }
          .width('100%')
          .height(58)
          .backgroundColor('#FFFFFF')
          .padding({ left: 6, right: 6 })
        }
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#FFF7FB')

      if (this.showPlayer) {
        PlayerPage({
          onClose: (): void => {
            AppStorage.setOrCreate<boolean>('showPlayer', false);
          }
        })
      }

      if (this.showCookie) {
        CookiePage({
          onClose: (): void => {
            this.showCookie = false;
          }
        })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FFF7FB')
  }
}
