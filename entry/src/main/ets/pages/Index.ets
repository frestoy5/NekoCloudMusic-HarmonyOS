import { common } from '@kit.AbilityKit';
import { Playlist, Song } from '../model/Models';
import { AppStore } from '../store/AppStore';
import { AppColors } from '../theme/Theme';
import { HomeTab } from '../components/HomeTab';
import { SearchTab } from '../components/SearchTab';
import { MineTab } from '../components/MineTab';
import { MiniPlayer } from '../components/MiniPlayer';
import { PlaylistPage } from './PlaylistPage';
import { PlayerPage } from './PlayerPage';
import { CookiePage } from './CookiePage';
import { SettingsPage } from './SettingsPage';

@Entry
@Component
struct Index {
  @StorageLink('showPlayer') showPlayer: boolean = false;
  @StorageLink('showQueue') showQueue: boolean = false;
  @StorageLink('currentSong') currentSong: Song | null = null;
  @State tab: number = 0;
  @State viewingPlaylist: Playlist | null = null;
  @State showCookie: boolean = false;
  @State showSettings: boolean = false;
  @State searchKeyword: string = '';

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
      AppStorage.setOrCreate<boolean>('showQueue', false);
      return true;
    }
    if (this.showCookie) {
      this.showCookie = false;
      return true;
    }
    if (this.showSettings) {
      this.showSettings = false;
      return true;
    }
    if (this.viewingPlaylist !== null) {
      this.viewingPlaylist = null;
      return true;
    }
    return false;
  }

  @Builder
  NavItem(index: number, icon: Resource, label: string) {
    Column() {
      Stack({ alignContent: Alignment.Center }) {
        if (this.tab === index) {
          Row()
            .width(46)
            .height(30)
            .borderRadius(15)
            .backgroundColor(AppColors.primarySoft)
        }
        Image(icon)
          .width(24)
          .height(24)
          .fillColor(this.tab === index ? AppColors.primary : AppColors.text)
      }
      .width(48)
      .height(30)
      Text(label)
        .fontSize(11)
        .fontColor(this.tab === index ? AppColors.primary : AppColors.text)
        .margin({ top: 3 })
    }
    .layoutWeight(1)
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .onClick(() => {
      this.tab = index;
      this.viewingPlaylist = null;
      this.searchKeyword = '';
    })
  }

  @Builder
  BottomNav() {
    Row() {
      this.NavItem(0, $r('app.media.ic_home'), '首页')
      this.NavItem(1, $r('app.media.ic_search'), '搜索')
      this.NavItem(2, $r('app.media.ic_person'), '我的')
    }
    .width('100%')
    .height(68)
    .padding({ left: 10, right: 10 })
    .backgroundColor('#B8FFFFFF')
    .backgroundBlurStyle(BlurStyle.Regular)
    .borderRadius(34)
    .shadow({ radius: 26, color: '#1A000000', offsetX: 0, offsetY: 10 })
    .alignItems(VerticalAlign.Center)
  }

  build() {
    Stack({ alignContent: Alignment.Bottom }) {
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
              },
              onSearch: (keyword: string): void => {
                this.searchKeyword = keyword;
                this.tab = 1;
              },
              onOpenSettings: (): void => {
                this.showSettings = true;
              }
            })
          } else if (this.tab === 1) {
            SearchTab({ initialKeyword: this.searchKeyword })
          } else {
            MineTab({
              onShowCookie: (): void => {
                this.showCookie = true;
              },
              onOpenPlaylist: (playlist: Playlist): void => {
                this.viewingPlaylist = playlist;
              },
              onOpenSettings: (): void => {
                this.showSettings = true;
              }
            })
          }
        }
        .width('100%')
        .height('100%')
      }

      Column() {
        MiniPlayer()
        if (this.viewingPlaylist === null) {
          Column() {
            this.BottomNav()
          }
          .width('100%')
          .padding({ left: 14, right: 14, bottom: 10 })
        }
      }
      .width('100%')

      if (this.showPlayer) {
        PlayerPage({
          onClose: (): void => {
            AppStorage.setOrCreate<boolean>('showPlayer', false);
            AppStorage.setOrCreate<boolean>('showQueue', false);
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

      if (this.showSettings) {
        SettingsPage({
          onClose: (): void => {
            this.showSettings = false;
          },
          onOpenCookie: (): void => {
            this.showSettings = false;
            this.showCookie = true;
          }
        })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppColors.bg)
  }
}

