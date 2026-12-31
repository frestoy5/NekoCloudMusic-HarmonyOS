import { common } from '@kit.AbilityKit';
import { promptAction } from '@kit.ArkUI';
import { AppStore } from '../store/AppStore';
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
  F_ITEM,
  F_TITLE
} from '../theme/Theme';
import {
  I_BRUSH,
  I_CHEVRON_RIGHT,
  I_EXTERNAL,
  I_INFO,
  I_PERSON,
  I_TRASH,
  I_VOLUME
} from '../theme/Icons';
import { IconGlyph } from '../components/IconGlyph';
import { applyThemeMode, nextThemeMode, themeModeLabel } from '../util/Appearance';
import { curves } from '@kit.ArkUI';

interface SettingRowDef {
  icon: Resource;
  title: string;
  color: ResourceColor;
  action: string;
}

/**
 * 设置页（lxmusic SettingsView 同款结构）：搜索卡 + 登录卡 + 分组行卡。
 * 每行 = 官方符号图标（淡圆底）+ 标题 + 右箭头；按压态 stateStyles 自绘，
 * 不用阴影，分组卡 16vp 圆角。
 */
@Component
export struct SettingsPage {
  onOpenAccount: () => void = () => {};
  @StorageLink('quality') quality: string = 'exhigh';
  @StorageLink('backgroundPlay') backgroundPlay: boolean = true;
  @StorageLink('cookie') cookie: string = '';
  @StorageLink('nickname') nickname: string = '';
  @StorageLink('avatar') avatar: string = '';
  @StorageLink('themeMode') themeMode: string = 'system';
  @StorageLink('favorites') favorites: Song[] = [];

  private groupPlay(): SettingRowDef[] {
    return [
      { icon: I_VOLUME, title: '播放音质：' + AppStore.qualityLabel(this.quality), color: C_ICON_BLUE, action: 'quality' },
      { icon: I_BRUSH, title: '外观：' + themeModeLabel(this.themeMode), color: C_ICON_PURPLE, action: 'theme' },
      { icon: I_TRASH, title: '清除本机收藏（' + this.favorites.length.toString() + ' 首）', color: C_ICON_CORAL, action: 'clear' }
    ];
  }

  private groupAbout(): SettingRowDef[] {
    return [
      { icon: I_INFO, title: '版本 ' + AppInfo.version, color: C_ICON_BLUE, action: 'version' },
      { icon: I_EXTERNAL, title: 'GitHub 源码', color: C_ICON_PURPLE, action: 'repo' }
    ];
  }

  private cycleQuality(): void {
    const next: string = AppStore.nextQuality();
    AppStore.setQuality(next).then(() => {
      promptAction.showToast({ message: '播放音质：' + AppStore.qualityLabel(next) });
    }).catch((err: Error) => {
      console.error('Failed to save quality: ' + err.message);
    });
  }

  private cycleTheme(): void {
    AppStore.setThemeMode(nextThemeMode(this.themeMode)).then(() => {
      animateTo({ duration: 320, curve: curves.springMotion(0.38, 0.9) }, () => {
        applyThemeMode(getContext(this) as common.UIAbilityContext, AppStore.getThemeMode());
        promptAction.showToast({ message: '主题：' + themeModeLabel(AppStore.getThemeMode()) });
      });
    }).catch((err: Error) => {
      console.error('Failed to save theme: ' + err.message);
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

  private onRowAction(action: string): void {
    if (action === 'quality') {
      this.cycleQuality();
    } else if (action === 'theme') {
      this.cycleTheme();
    } else if (action === 'clear') {
      this.clearFavorites();
    } else if (action === 'repo') {
      this.openRepo();
    }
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
  SettingRow(row: SettingRowDef, position: number, count: number) {
    Row({ space: 12 }) {
      Row() {
        IconGlyph({ symbol: row.icon, iconSize: 19, color: row.color })
      }
      .width(34)
      .height(34)
      .borderRadius(17)
      .backgroundColor(C_FILL_SOFT)
      .justifyContent(FlexAlign.Center)
      .alignItems(VerticalAlign.Center)
      Text(row.title)
        .fontSize(F_ITEM)
        .fontColor(C_TEXT)
        .layoutWeight(1)
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
      IconGlyph({ symbol: I_CHEVRON_RIGHT, iconSize: 16, color: C_CHEVRON })
    }
    .width('100%')
    .height(56)
    .padding({ left: 14, right: 12 })
    .alignItems(VerticalAlign.Center)
    .stateStyles({
      pressed: {
        .backgroundColor(C_FILL_SOFT)
      }
    })
    .onClick(() => {
      this.onRowAction(row.action);
    })
  }

  @Builder
  RowCard(rows: SettingRowDef[]) {
    Column() {
      ForEach(rows, (row: SettingRowDef, index: number) => {
        this.SettingRow(row, index, rows.length)
        if (index < rows.length - 1) {
          Divider()
            .strokeWidth(0.6)
            .color(C_DIVIDER)
            .margin({ left: 60, right: 14 })
        }
      }, (row: SettingRowDef): string => row.action)
    }
    .width('100%')
    .backgroundColor(C_CARD)
    .borderRadius(16)
    .clip(true)
  }

  build() {
    Column() {
      Text('设置')
        .fontSize(F_TITLE)
        .fontWeight(FontWeight.Bold)
        .fontColor(C_TEXT)
        .width('100%')
        .padding({ left: 20, right: 16, top: 18, bottom: 4 })

      Scroll() {
        Column() {
          // 登录音乐卡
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
                  IconGlyph({ symbol: I_PERSON, iconSize: 21, color: C_RED })
                }
                .width(44)
                .height(44)
                .borderRadius(22)
                .backgroundColor(C_FILL_SOFT)
                .justifyContent(FlexAlign.Center)
              }
              Column({ space: 3 }) {
                Text(this.nickname.length > 0 ? this.nickname : (this.cookie.length > 0 ? '已导入 Cookie' : '登录音乐'))
                  .fontSize(16)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(C_TEXT)
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
                Text(this.cookie.length > 0 ? '网易云账号已登录' : '导入 Cookie 后同步账号歌单')
                  .fontSize(12)
                  .fontColor(C_TEXT_SUB)
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
              }
              .layoutWeight(1)
              .alignItems(HorizontalAlign.Start)
              IconGlyph({ symbol: I_CHEVRON_RIGHT, iconSize: 16, color: C_CHEVRON })
            }
            .width('100%')
            .padding({ left: 14, right: 12, top: 14, bottom: 14 })
            .alignItems(VerticalAlign.Center)
            .stateStyles({
              pressed: {
                .backgroundColor(C_FILL_SOFT)
              }
            })
            .onClick(() => {
              this.onOpenAccount();
            })
          }
          .width('100%')
          .backgroundColor(C_CARD)
          .borderRadius(16)

          this.SectionLabel('播放')

          this.RowCard(this.groupPlay())

          Column() {
            Row({ space: 12 }) {
              Column({ space: 3 }) {
                Text('后台播放')
                  .fontSize(F_ITEM)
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
            .height(64)
            .padding({ left: 14, right: 12 })
            .alignItems(VerticalAlign.Center)
          }
          .width('100%')
          .backgroundColor(C_CARD)
          .borderRadius(16)
          .margin({ top: 8 })

          this.SectionLabel('关于')

          this.RowCard(this.groupAbout())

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
