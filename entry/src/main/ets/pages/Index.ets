import { common } from '@kit.AbilityKit';
import { Playlist } from '../model/Models';
import { AppStore } from '../store/AppStore';
import { AppInfo } from '../theme/Theme';
import {
  C_BG,
  C_CARD,
  C_GLASS,
  C_GLASS_MASK_EDGE,
  C_GLASS_EDGE,
  C_OVERLAY,
  C_RED,
  C_RED_TINT,
  C_TAB_UNSELECTED,
  C_TEXT,
  C_TEXT_SUB,
  C_TEXT_WEAK,
  F_TAB,
  F_TITLE
} from '../theme/Theme';
import {
  I_CLOSE,
  I_DYNAMIC,
  I_HISTORY,
  I_HISTORY_FILL,
  I_HOME,
  I_HOME_FILL,
  I_MENU,
  I_PERSON,
  I_SEARCH,
  I_SETTINGS
} from '../theme/Icons';
import { IconGlyph } from '../components/IconGlyph';
import { CircleIconButton } from '../components/CircleIconButton';
import { MiniPlayer } from '../components/MiniPlayer';
import { HomeTab } from '../components/HomeTab';
import { DynamicsTab } from '../components/DynamicsTab';
import { HistoryTab } from '../components/HistoryTab';
import { PlaylistPage } from './PlaylistPage';
import { PlayerPage } from './PlayerPage';
import { CookiePage } from './CookiePage';
import { SettingsPage } from './SettingsPage';
import { SearchPage } from './SearchPage';
import { AccountPage } from './AccountPage';

const TAB_TITLES: string[] = ['首页', '动态', '历史'];

@Entry
@Component
struct Index {
  @StorageLink('showPlayer') showPlayer: boolean = false;
  @StorageLink('showQueue') showQueue: boolean = false;
  @State tab: number = 0;
  @State viewingPlaylist: Playlist | null = null;
  @State showCookie: boolean = false;
  @State showSettings: boolean = false;
  @State showSearch: boolean = false;
  @State showAccount: boolean = false;
  @State showDrawer: boolean = false;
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
      if (this.showQueue) {
        AppStorage.setOrCreate<boolean>('showQueue', false);
        return true;
      }
      AppStorage.setOrCreate<boolean>('showPlayer', false);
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
    if (this.showAccount) {
      this.showAccount = false;
      return true;
    }
    if (this.showSearch) {
      this.showSearch = false;
      this.searchKeyword = '';
      return true;
    }
    if (this.showDrawer) {
      this.showDrawer = false;
      return true;
    }
    if (this.viewingPlaylist !== null) {
      this.viewingPlaylist = null;
      return true;
    }
    if (this.tab !== 0) {
      this.tab = 0;
      return true;
    }
    return false;
  }

  private pageTitle(): string {
    return TAB_TITLES[this.tab];
  }

  private openSearch(keyword: string): void {
    this.searchKeyword = keyword;
    this.showSearch = true;
  }

  @Builder
  PageTopBar() {
    Row() {
      CircleIconButton({
        icon: I_MENU,
        iconSize: 21,
        buttonSize: 40,
        edgeColor: C_GLASS_EDGE,
        onTap: () => {
          this.showDrawer = true;
        }
      })
      Text(this.pageTitle())
        .fontSize(F_TITLE)
        .fontWeight(FontWeight.Bold)
        .fontColor(C_TEXT)
        .margin({ left: 10 })
        .layoutWeight(1)
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
      CircleIconButton({
        icon: I_SEARCH,
        iconSize: 20,
        buttonSize: 40,
        onTap: () => {
          this.openSearch('');
        }
      })
      if (this.tab === 0) {
        CircleIconButton({
          icon: I_SETTINGS,
          iconSize: 20,
          buttonSize: 40,
          onTap: () => {
            this.showSettings = true;
          }
        })
          .margin({ left: 8 })
      }
    }
    .width('100%')
    .height(60)
    .padding({ left: 12, right: 12 })
    .alignItems(VerticalAlign.Center)
    .backgroundColor(C_BG)
  }

  @Builder
  NavItem(index: number, icon: Resource, iconFill: Resource, label: string) {
    Column() {
      IconGlyph({
        symbol: this.tab === index ? iconFill : icon,
        iconSize: 23,
        color: this.tab === index ? C_RED : C_TAB_UNSELECTED
      })
      Text(label)
        .fontSize(F_TAB)
        .fontColor(this.tab === index ? C_RED : C_TAB_UNSELECTED)
        .margin({ top: 2 })
    }
    .layoutWeight(1)
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .onClick(() => {
      this.tab = index;
      this.viewingPlaylist = null;
    })
  }

  @Builder
  BottomNav() {
    Row() {
      this.NavItem(0, I_HOME, I_HOME_FILL, '首页')
      this.NavItem(1, I_DYNAMIC, I_DYNAMIC, '动态')
      this.NavItem(2, I_HISTORY, I_HISTORY_FILL, '历史')
    }
    .width('100%')
    .height(56)
    .padding({ left: 8, right: 8 })
    .backgroundColor(C_GLASS)
    .backgroundBlurStyle(BlurStyle.Regular)
    .border({ width: 0.8, color: C_GLASS_MASK_EDGE })
    .borderRadius(28)
    .alignItems(VerticalAlign.Center)
  }

  @Builder
  DrawerTab(index: number, icon: Resource, iconFill: Resource, label: string) {
    Row({ space: 12 }) {
      IconGlyph({
        symbol: this.tab === index ? iconFill : icon,
        iconSize: 22,
        color: this.tab === index ? C_RED : C_TEXT
      })
      Text(label)
        .fontSize(16)
        .fontWeight(this.tab === index ? FontWeight.Medium : FontWeight.Normal)
        .fontColor(this.tab === index ? C_RED : C_TEXT)
    }
    .width('100%')
    .height(46)
    .padding({ left: 14 })
    .backgroundColor(this.tab === index ? C_RED_TINT : '#00000000')
    .borderRadius(12)
    .alignItems(VerticalAlign.Center)
    .onClick(() => {
      this.tab = index;
      this.viewingPlaylist = null;
      this.showDrawer = false;
    })
  }

  @Builder
  Drawer() {
    Stack({ alignContent: Alignment.Start }) {
      Row()
        .width('100%')
        .height('100%')
        .backgroundColor(C_OVERLAY)
        .onClick(() => {
          this.showDrawer = false;
        })
      Column() {
        Row() {
          Column({ space: 3 }) {
            Text('YuefanBox')
              .fontSize(22)
              .fontWeight(FontWeight.Bold)
              .fontColor(C_TEXT)
            Text('HarmonyOS')
              .fontSize(12)
              .fontColor(C_TEXT_SUB)
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Start)
          CircleIconButton({
            icon: I_CLOSE,
            iconSize: 18,
            buttonSize: 36,
            bgColor: C_RED_TINT,
            edgeColor: '#00000000',
            iconColor: C_RED,
            onTap: () => {
              this.showDrawer = false;
            }
          })
        }
        .width('100%')
        .padding({ left: 18, right: 12, top: 16, bottom: 14 })
        .alignItems(VerticalAlign.Center)

        Column() {
          this.DrawerTab(0, I_HOME, I_HOME_FILL, '首页')
          this.DrawerTab(1, I_DYNAMIC, I_DYNAMIC, '动态')
          this.DrawerTab(2, I_HISTORY, I_HISTORY_FILL, '历史')
        }
        .width('100%')
        .padding({ left: 8, right: 8 })

        Divider()
          .strokeWidth(0.6)
          .color(C_GLASS_MASK_EDGE)
          .margin({ left: 18, right: 18, top: 12, bottom: 12 })

        Column() {
          Row({ space: 12 }) {
            IconGlyph({ symbol: I_PERSON, iconSize: 22, color: C_TEXT })
            Text('账号中心')
              .fontSize(16)
              .fontColor(C_TEXT)
          }
          .width('100%')
          .height(46)
          .padding({ left: 14 })
          .alignItems(VerticalAlign.Center)
          .onClick(() => {
            this.showDrawer = false;
            this.showAccount = true;
          })

          Row({ space: 12 }) {
            IconGlyph({ symbol: I_SETTINGS, iconSize: 21, color: C_TEXT })
            Text('设置')
              .fontSize(16)
              .fontColor(C_TEXT)
          }
          .width('100%')
          .height(46)
          .padding({ left: 14 })
          .alignItems(VerticalAlign.Center)
          .onClick(() => {
            this.showDrawer = false;
            this.showSettings = true;
          })
        }
        .width('100%')
        .padding({ left: 8, right: 8 })

        Blank()
        Text('YuefanBox HarmonyOS · ' + AppInfo.version)
          .fontSize(11)
          .fontColor(C_TEXT_WEAK)
          .padding({ left: 18, bottom: 18 })
          .width('100%')
      }
      .width('78%')
      .height('100%')
      .backgroundColor(C_CARD)
      .borderRadius({ topRight: 18, bottomRight: 18 })
      .shadow({ radius: 24, color: '#33000000', offsetX: 4, offsetY: 0 })
    }
    .width('100%')
    .height('100%')
  }

  build() {
    Stack({ alignContent: Alignment.Bottom }) {
      Column() {
        if (this.viewingPlaylist === null) {
          this.PageTopBar()
        }
        if (this.viewingPlaylist !== null) {
          Column() {
            PlaylistPage({
              playlist: this.viewingPlaylist as Playlist,
              onBack: (): void => {
                this.viewingPlaylist = null;
              }
            })
          }
          .width('100%')
          .layoutWeight(1)
        } else {
          Column() {
            if (this.tab === 0) {
              HomeTab({
                onOpenPlaylist: (playlist: Playlist): void => {
                  this.viewingPlaylist = playlist;
                },
                onSearch: (keyword: string): void => {
                  this.openSearch(keyword);
                }
              })
            } else if (this.tab === 1) {
              DynamicsTab()
            } else {
              HistoryTab({
                onOpenPlaylist: (playlist: Playlist): void => {
                  this.viewingPlaylist = playlist;
                },
                onShowCookie: (): void => {
                  this.showCookie = true;
                }
              })
            }
          }
          .width('100%')
          .layoutWeight(1)
        }
      }
      .width('100%')
      .height('100%')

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

      if (this.showDrawer) {
        this.Drawer()
      }

      if (this.showSearch) {
        SearchPage({
          initialKeyword: this.searchKeyword,
          onClose: (): void => {
            this.showSearch = false;
            this.searchKeyword = '';
          }
        })
      }

      if (this.showAccount) {
        AccountPage({
          onClose: (): void => {
            this.showAccount = false;
          },
          onShowCookie: (): void => {
            this.showCookie = true;
          },
          onOpenPlaylist: (playlist: Playlist): void => {
            this.viewingPlaylist = playlist;
            this.showAccount = false;
          },
          onOpenSettings: (): void => {
            this.showSettings = true;
          }
        })
      }

      if (this.showSettings) {
        SettingsPage({
          onClose: (): void => {
            this.showSettings = false;
          },
          onOpenCookie: (): void => {
            this.showCookie = true;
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

      if (this.showPlayer) {
        PlayerPage({
          onClose: (): void => {
            AppStorage.setOrCreate<boolean>('showPlayer', false);
            AppStorage.setOrCreate<boolean>('showQueue', false);
          }
        })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(C_BG)
  }
}
