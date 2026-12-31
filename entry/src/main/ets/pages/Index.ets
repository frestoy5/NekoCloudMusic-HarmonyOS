import { common } from '@kit.AbilityKit';
import { curves } from '@kit.ArkUI';
import { Playlist } from '../model/Models';
import { AppStore } from '../store/AppStore';
import {
  C_BG,
  C_GLASS,
  C_GLASS_MASK_EDGE,
  C_RED,
  C_TAB_UNSELECTED,
  F_TAB
} from '../theme/Theme';
import {
  I_HOME,
  I_HOME_FILL,
  I_LIBRARY,
  I_LIBRARY_FILL,
  I_SEARCH,
  I_SETTINGS,
  I_SETTINGS_FILL
} from '../theme/Icons';
import { IconGlyph } from '../components/IconGlyph';
import { pageAppear, sheetAppear, tabAppear, fadeAppear, pressCurve } from '../theme/Motion';
import { MiniPlayer } from '../components/MiniPlayer';
import { SelectionBar } from '../components/SelectionBar';
import { HomeTab } from '../components/HomeTab';
import { HistoryTab } from '../components/HistoryTab';
import { SearchPage } from './SearchPage';
import { SettingsPage } from './SettingsPage';
import { AccountPage } from './AccountPage';
import { PlaylistPage } from './PlaylistPage';
import { PlayerPage } from './PlayerPage';
import { CookiePage } from './CookiePage';
import { WebLoginPage } from './WebLoginPage';
import { contentWidth } from '../ui/Layout';

@Entry
@Component
struct Index {
  @StorageLink('showPlayer') showPlayer: boolean = false;
  @StorageLink('showQueue') showQueue: boolean = false;
  @State tab: number = 0;
  @State viewingPlaylist: Playlist | null = null;
  @State showCookie: boolean = false;
  @State showAccount: boolean = false;
  @State webLoginSource: string = '';
  @StorageLink('selectActive') selectActive: boolean = false;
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
        animateTo({ duration: 200, curve: Curve.EaseOut }, () => {
          AppStorage.setOrCreate<boolean>('showQueue', false);
        });
        return true;
      }
      animateTo({ duration: 260, curve: Curve.EaseInOut }, () => {
        AppStorage.setOrCreate<boolean>('showPlayer', false);
      });
      return true;
    }
    if (this.webLoginSource.length > 0) {
      this.webLoginSource = '';
      return true;
    }
    if (this.showCookie) {
      this.showCookie = false;
      return true;
    }
    if (this.showAccount) {
      this.showAccount = false;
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

  private openSearch(keyword: string): void {
    animateTo({ duration: 220, curve: curves.springMotion(0.35, 0.9) }, () => {
      this.searchKeyword = keyword;
      this.tab = 1;
    });
  }

  private closeOverlay(action: () => void): void {
    animateTo({ duration: 240, curve: Curve.EaseOut }, action);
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
      animateTo({ duration: 220, curve: curves.springMotion(0.35, 0.9) }, () => {
        this.tab = index;
        this.viewingPlaylist = null;
        this.searchKeyword = '';
      });
    })
  }

  @Builder
  BottomNav() {
    Row() {
      this.NavItem(0, I_HOME, I_HOME_FILL, '首页')
      this.NavItem(1, I_SEARCH, I_SEARCH, '搜索')
      this.NavItem(2, I_LIBRARY, I_LIBRARY_FILL, '曲库')
      this.NavItem(3, I_SETTINGS, I_SETTINGS_FILL, '设置')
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

  build() {
    Stack({ alignContent: Alignment.Bottom }) {
      Column() {
        Column() {
        if (this.viewingPlaylist !== null) {
          PlaylistPage({
            playlist: this.viewingPlaylist as Playlist,
            onBack: (): void => {
              this.closeOverlay(() => {
                this.viewingPlaylist = null;
              });
            }
          })
        } else if (this.tab === 0) {
          HomeTab({
            onOpenPlaylist: (playlist: Playlist): void => {
              this.viewingPlaylist = playlist;
            },
            onSearch: (keyword: string): void => {
              this.openSearch(keyword);
            }
          })
        } else if (this.tab === 1) {
          SearchPage({
            initialKeyword: this.searchKeyword,
            onClose: (): void => {
              this.tab = 0;
              this.searchKeyword = '';
            }
          })
        } else if (this.tab === 2) {
          HistoryTab({
            onOpenPlaylist: (playlist: Playlist): void => {
              this.viewingPlaylist = playlist;
            },
            onShowCookie: (): void => {
              this.showCookie = true;
            },
            onOpenWebLogin: (source: string): void => {
              this.webLoginSource = source;
            },
            onSearch: (keyword: string): void => {
              this.openSearch(keyword);
            }
          })
        } else {
          SettingsPage({
            onOpenAccount: (): void => {
              animateTo({ duration: 240, curve: curves.springMotion(0.35, 0.9) }, () => {
                this.showAccount = true;
              });
            }
          })
        }
        }
        .width(contentWidth())
        .height('100%')
        .transition(tabAppear())
        .alignItems(HorizontalAlign.Center)
      }
      .width('100%')
      .height('100%')

      Column() {
        if (this.selectActive) {
          SelectionBar({ pool: [] })
        } else {
          MiniPlayer()
        }
        if (this.viewingPlaylist === null) {
          Column() {
            this.BottomNav()
          }
          .width('100%')
          .padding({ left: 14, right: 14, bottom: 10 })
        }
      }
      .width('100%')

      if (this.showAccount) {
        AccountPage({
          onClose: (): void => {
            this.closeOverlay(() => {
              this.showAccount = false;
            });
          },
          onShowCookie: (): void => {
            this.showCookie = true;
          },
          onOpenPlaylist: (playlist: Playlist): void => {
            this.viewingPlaylist = playlist;
            this.showAccount = false;
          },
          onOpenSettings: (): void => {
            animateTo({ duration: 240, curve: curves.springMotion(0.35, 0.9) }, () => {
              this.showAccount = false;
              this.tab = 3;
            });
          },
          onOpenWebLogin: (source: string): void => {
            animateTo({ duration: 240, curve: curves.springMotion(0.35, 0.9) }, () => {
              this.webLoginSource = source;
            });
          }
        })
        .transition(sheetAppear())
      }

      if (this.webLoginSource.length > 0) {
        WebLoginPage({
          source: this.webLoginSource,
          onClose: (): void => {
            this.closeOverlay(() => {
              this.webLoginSource = '';
            });
          },
          onDone: (): void => {
            this.closeOverlay(() => {
              this.webLoginSource = '';
              AppStorage.setOrCreate<number>('loginRevision', Date.now());
            });
          }
        })
        .transition(sheetAppear())
      }

      if (this.showCookie) {
        CookiePage({
          onClose: (): void => {
            this.closeOverlay(() => {
              this.showCookie = false;
            });
          }
        })
        .transition(sheetAppear())
      }

      if (this.showPlayer) {
        PlayerPage({
          onClose: (): void => {
            this.closeOverlay(() => {
              AppStorage.setOrCreate<boolean>('showPlayer', false);
              AppStorage.setOrCreate<boolean>('showQueue', false);
            });
          }
        })
        .transition(sheetAppear())
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(C_BG)
  }
}
