import { common } from '@kit.AbilityKit';
import { promptAction } from '@kit.ArkUI';
import { AppStore } from '../store/AppStore';
import { applyThemeMode, nextThemeMode, themeModeLabel } from '../util/Appearance';
import { curves } from '@kit.ArkUI';
import { PlayerController } from '../player/PlayerController';
import { Song } from '../model/Models';
import { imageUrl } from '../util/Format';
import {
  AppInfo,
  C_BG,
  C_CARD,
  C_CHEVRON,
  C_DIVIDER,
  C_FILL_SOFT,
  C_ICON_BLUE,
  C_ICON_CORAL,
  C_ICON_GREEN,
  C_ICON_ORANGE,
  C_ICON_PURPLE,
  C_ON_ACCENT,
  C_RED,
  C_TEXT,
  C_TEXT_SUB,
  C_TEXT_WEAK,
  F_TITLE
} from '../theme/Theme';
import {
  I_BRUSH,
  I_CHEVRON_RIGHT,
  I_EXTERNAL,
  I_INFO,
  I_PERSON,
  I_PLAY_CIRCLE,
  I_TRASH,
  I_VOLUME
} from '../theme/Icons';
import { IconGlyph } from '../components/IconGlyph';

@Component
export struct SettingsPage {
  onOpenAccount: () => void = () => {};
  @StorageLink('quality') quality: string = 'exhigh';
  @StorageLink('themeMode') themeMode: string = 'system';
  @StorageLink('backgroundPlay') backgroundPlay: boolean = true;
  @StorageLink('cookie') cookie: string = '';
  @StorageLink('nickname') nickname: string = '';
  @StorageLink('avatar') avatar: string = '';
  @StorageLink('favorites') favorites: Song[] = [];

  private cycleTheme(): void {
    const next: string = nextThemeMode(this.themeMode);
    AppStore.setThemeMode(next).then(() => {
      animateTo({ duration: 320, curve: curves.springMotion(0.38, 0.9) }, () => {
        applyThemeMode(getContext(this) as common.UIAbilityContext, next);
        promptAction.showToast({ message: '主题：' + themeModeLabel(next) });
      });
    }).catch((err: Error) => {
      console.error('Failed to save theme: ' + err.message);
    });
  }

  private cycleQuality(): void {
    const next: string = AppStore.nextQuality();
    AppStore.setQuality(next).then(() => {
      promptAction.showToast({ message: '播放音质：' + AppStore.qualityLabel(next) });
    }).catch((err: Error) => {
      console.error('Failed to save quality: ' + err.message);
    });
  }

  private changeBackgroundPlay(enabled: boolean): void {
    AppStore.setBackgroundPlay(enabled).then(() => {
      PlayerController.get().updateBackgroundSetting();
    }).catch((err: Error) => {
      console.error('Failed to save background setting: ' + err.message);
    });
  }

  private clearFavorites(): void {
    if (this.favorites.length === 0) {
      promptAction.showToast({ message: '本机收藏已经是空的' });
      return;
    }
    AlertDialog.show({
      title: '清除本机收藏',
      message: '确定要清空本机的收藏歌曲吗？此操作不会影响网易云账号里的歌单。',
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '清除',
        fontColor: C_RED,
        action: () => {
          AppStore.clearFavorites().then(() => {
            promptAction.showToast({ message: '已清除本机收藏' });
          }).catch((err: Error) => {
            console.error('Failed to clear favorites: ' + err.message);
          });
        }
      }
    });
  }

  private openRepo(): void {
    const context: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;
    context.openLink(AppInfo.repoUrl).catch((err: Error) => {
      promptAction.showToast({ message: '无法打开链接：' + err.message });
    });
  }

  @Builder
  SectionLabel(text: string) {
    Text(text)
      .fontSize(14)
      .fontColor(C_TEXT_SUB)
      .width('100%')
      .margin({ left: 12, top: 20, bottom: 8 })
  }

  @Builder
  IconBadge(symbol: Resource, color: ResourceColor) {
    Row() {
      IconGlyph({ symbol: symbol, iconSize: 20, color: color })
    }
    .width(36)
    .height(36)
    .borderRadius(18)
    .backgroundColor(C_FILL_SOFT)
    .justifyContent(FlexAlign.Center)
    .alignItems(VerticalAlign.Center)
  }

  build() {
    Column() {
      Row() {
        Text('设置')
          .fontSize(F_TITLE)
          .fontWeight(FontWeight.Bold)
          .fontColor(C_TEXT)
      }
      .width('100%')
      .height(64)
      .padding({ left: 20, right: 16 })
      .alignItems(VerticalAlign.Center)

      Scroll() {
        Column() {
          Column() {
            Row({ space: 12 }) {
              if (this.avatar.length > 0) {
                Image(imageUrl(this.avatar, 200))
                  .width(44)
                  .height(44)
                  .borderRadius(22)
                  .objectFit(ImageFit.Cover)
                  .backgroundColor(C_FILL_SOFT)
              } else {
                Row() {
                  IconGlyph({ symbol: I_PERSON, iconSize: 22, color: C_RED })
                }
                .width(44)
                .height(44)
                .borderRadius(22)
                .backgroundColor(C_FILL_SOFT)
                .justifyContent(FlexAlign.Center)
              }
              Column({ space: 3 }) {
                Text(this.nickname.length > 0 ? this.nickname : (this.cookie.length > 0 ? '已导入 Cookie' : '网易云账号'))
                  .fontSize(16)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(C_TEXT)
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
                Text(this.cookie.length > 0 ? '已登录 · 点击管理账号' : '导入 Cookie 后同步账号歌单')
                  .fontSize(12)
                  .fontColor(C_TEXT_SUB)
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
              }
              .layoutWeight(1)
              .alignItems(HorizontalAlign.Start)
              Button(this.cookie.length > 0 ? '管理' : '导入')
                .height(32)
                .fontSize(13)
                .fontColor(C_ON_ACCENT)
                .backgroundColor(C_RED)
                .borderRadius(16)
                .padding({ left: 14, right: 14 })
                .onClick(() => {
                  this.onOpenAccount();
                })
            }
            .width('100%')
            .padding({ left: 14, right: 12, top: 14, bottom: 14 })
            .alignItems(VerticalAlign.Center)
          }
          .width('100%')
          .backgroundColor(C_CARD)
          .borderRadius(16)
          .onClick(() => {
            this.onOpenAccount();
          })

          this.SectionLabel('通用')

          Column() {
            Row({ space: 12 }) {
              this.IconBadge(I_BRUSH, C_ICON_PURPLE)
              Text('主题')
                .fontSize(16)
                .fontColor(C_TEXT)
              Blank()
              Text(themeModeLabel(this.themeMode))
                .fontSize(13)
                .fontColor(C_TEXT_SUB)
              IconGlyph({ symbol: I_CHEVRON_RIGHT, iconSize: 17, color: C_CHEVRON })
            }
            .width('100%')
            .height(58)
            .padding({ left: 14, right: 12 })
            .alignItems(VerticalAlign.Center)
            .onClick(() => {
              this.cycleTheme();
            })

            Divider()
              .strokeWidth(0.6)
              .color(C_DIVIDER)
              .margin({ left: 60, right: 14 })

            Row({ space: 12 }) {
              this.IconBadge(I_VOLUME, C_ICON_BLUE)
              Text('播放音质')
                .fontSize(16)
                .fontColor(C_TEXT)
              Blank()
              Text(AppStore.qualityLabel(this.quality))
                .fontSize(13)
                .fontColor(C_TEXT_SUB)
              IconGlyph({ symbol: I_CHEVRON_RIGHT, iconSize: 17, color: C_CHEVRON })
            }
            .width('100%')
            .height(58)
            .padding({ left: 14, right: 12 })
            .alignItems(VerticalAlign.Center)
            .onClick(() => {
              this.cycleQuality();
            })

            Divider()
              .strokeWidth(0.6)
              .color(C_DIVIDER)
              .margin({ left: 60, right: 14 })

            Row({ space: 12 }) {
              this.IconBadge(I_PLAY_CIRCLE, C_ICON_GREEN)
              Column({ space: 3 }) {
                Text('后台播放')
                  .fontSize(16)
                  .fontColor(C_TEXT)
                Text('切到后台或锁屏时继续播放')
                  .fontSize(12)
                  .fontColor(C_TEXT_SUB)
              }
              .layoutWeight(1)
              .alignItems(HorizontalAlign.Start)
              Toggle({ type: ToggleType.Switch, isOn: this.backgroundPlay })
                .selectedColor(C_RED)
                .onChange((isOn: boolean) => {
                  this.changeBackgroundPlay(isOn);
                })
            }
            .width('100%')
            .height(68)
            .padding({ left: 14, right: 12 })
            .alignItems(VerticalAlign.Center)
          }
          .width('100%')
          .backgroundColor(C_CARD)
          .borderRadius(16)

          this.SectionLabel('数据')

          Column() {
            Row({ space: 12 }) {
              this.IconBadge(I_TRASH, C_ICON_CORAL)
              Text('清除本机收藏')
                .fontSize(16)
                .fontColor(C_TEXT)
              Blank()
              Text(this.favorites.length.toString() + ' 首')
                .fontSize(13)
                .fontColor(C_TEXT_SUB)
              IconGlyph({ symbol: I_CHEVRON_RIGHT, iconSize: 17, color: C_CHEVRON })
            }
            .width('100%')
            .height(58)
            .padding({ left: 14, right: 12 })
            .alignItems(VerticalAlign.Center)
            .onClick(() => {
              this.clearFavorites();
            })
          }
          .width('100%')
          .backgroundColor(C_CARD)
          .borderRadius(16)

          this.SectionLabel('关于')

          Column() {
            Row({ space: 12 }) {
              this.IconBadge(I_INFO, C_ICON_BLUE)
              Text('版本')
                .fontSize(16)
                .fontColor(C_TEXT)
              Blank()
              Text(AppInfo.version)
                .fontSize(13)
                .fontColor(C_TEXT_SUB)
            }
            .width('100%')
            .height(58)
            .padding({ left: 14, right: 14 })
            .alignItems(VerticalAlign.Center)

            Divider()
              .strokeWidth(0.6)
              .color(C_DIVIDER)
              .margin({ left: 60, right: 14 })

            Row({ space: 12 }) {
              this.IconBadge(I_EXTERNAL, C_ICON_PURPLE)
              Text('GitHub 源码')
                .fontSize(16)
                .fontColor(C_TEXT)
              Blank()
              IconGlyph({ symbol: I_CHEVRON_RIGHT, iconSize: 17, color: C_CHEVRON })
            }
            .width('100%')
            .height(58)
            .padding({ left: 14, right: 12 })
            .alignItems(VerticalAlign.Center)
            .onClick(() => {
              this.openRepo();
            })
          }
          .width('100%')
          .backgroundColor(C_CARD)
          .borderRadius(16)

          Text('NekoMusicA · HarmonyOS · GPL-3.0')
            .fontSize(12)
            .fontColor(C_TEXT_WEAK)
            .width('100%')
            .textAlign(TextAlign.Center)
            .margin({ top: 24, bottom: 30 })

          Row().height(170)
        }
        .width('100%')
        .padding({ left: 16, right: 16 })
        .alignItems(HorizontalAlign.Start)
      }
      .width('100%')
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(C_BG)
  }
}
