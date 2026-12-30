import { common } from '@kit.AbilityKit';
import { promptAction } from '@kit.ArkUI';
import { AppStore } from '../store/AppStore';
import { PlayerController } from '../player/PlayerController';
import { AppColors, AppInfo } from '../theme/Theme';
import { CircleIconButton } from '../components/CircleIconButton';
import { Song } from '../model/Models';

@Component
export struct SettingsPage {
  onClose: () => void = () => {};
  onOpenCookie: () => void = () => {};
  @StorageLink('quality') quality: string = 'exhigh';
  @StorageLink('backgroundPlay') backgroundPlay: boolean = true;
  @StorageLink('cookie') cookie: string = '';
  @StorageLink('favorites') favorites: Song[] = [];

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
        fontColor: AppColors.danger,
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
      .fontColor(AppColors.textSecondary)
      .width('100%')
      .margin({ left: 12, top: 22, bottom: 10 })
  }

  @Builder
  AccountRow() {
    Row() {
      Text('网易云账号')
        .fontSize(17)
        .fontColor(AppColors.text)
      Blank()
      Text(this.cookie.length > 0 ? '已登录' : '未登录')
        .fontSize(14)
        .fontColor(AppColors.textSecondary)
      Image($r('app.media.ic_chevron_right'))
        .width(18)
        .height(18)
        .fillColor(AppColors.textMuted)
        .margin({ left: 4 })
    }
    .width('100%')
    .height(58)
    .padding({ left: 18, right: 12 })
    .alignItems(VerticalAlign.Center)
    .onClick(() => {
      this.onOpenCookie();
    })
  }

  build() {
    Column() {
      Row() {
        Text('设置')
          .fontSize(34)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppColors.text)
        Blank()
        CircleIconButton({
          icon: $r('app.media.ic_close'),
          bgColor: '#E6FFFFFF',
          buttonSize: 44,
          iconSize: 22,
          onTap: () => {
            this.onClose();
          }
        })
      }
      .width('100%')
      .padding({ left: 20, right: 16, top: 18, bottom: 6 })
      .alignItems(VerticalAlign.Center)

      Scroll() {
        Column() {
          this.SectionLabel('通用')

          Column() {
            Row() {
              Text('播放音质')
                .fontSize(17)
                .fontColor(AppColors.text)
              Blank()
              Text(AppStore.qualityLabel(this.quality))
                .fontSize(14)
                .fontColor(AppColors.textSecondary)
              Image($r('app.media.ic_chevron_right'))
                .width(18)
                .height(18)
                .fillColor(AppColors.textMuted)
                .margin({ left: 4 })
            }
            .width('100%')
            .height(58)
            .padding({ left: 18, right: 12 })
            .alignItems(VerticalAlign.Center)
            .onClick(() => {
              this.cycleQuality();
            })

            Divider()
              .strokeWidth(0.5)
              .color(AppColors.divider)
              .margin({ left: 18, right: 18 })

            Row() {
              Column() {
                Text('后台播放')
                  .fontSize(17)
                  .fontColor(AppColors.text)
                Text('切到后台或锁屏时继续播放')
                  .fontSize(12)
                  .fontColor(AppColors.textSecondary)
                  .margin({ top: 4 })
              }
              .layoutWeight(1)
              .alignItems(HorizontalAlign.Start)

              Toggle({ type: ToggleType.Switch, isOn: this.backgroundPlay })
                .selectedColor(AppColors.primary)
                .onChange((isOn: boolean) => {
                  this.changeBackgroundPlay(isOn);
                })
            }
            .width('100%')
            .height(76)
            .padding({ left: 18, right: 14 })
            .alignItems(VerticalAlign.Center)
          }
          .width('100%')
          .backgroundColor(AppColors.surface)
          .borderRadius(24)

          this.SectionLabel('账号')

          Column() {
            this.AccountRow()
          }
          .width('100%')
          .backgroundColor(AppColors.surface)
          .borderRadius(24)

          this.SectionLabel('数据')

          Column() {
            Row() {
              Text('清除本机收藏')
                .fontSize(17)
                .fontColor(AppColors.text)
              Blank()
              Text(this.favorites.length.toString() + ' 首')
                .fontSize(14)
                .fontColor(AppColors.textSecondary)
              Image($r('app.media.ic_chevron_right'))
                .width(18)
                .height(18)
                .fillColor(AppColors.textMuted)
                .margin({ left: 4 })
            }
            .width('100%')
            .height(58)
            .padding({ left: 18, right: 12 })
            .alignItems(VerticalAlign.Center)
            .onClick(() => {
              this.clearFavorites();
            })
          }
          .width('100%')
          .backgroundColor(AppColors.surface)
          .borderRadius(24)

          this.SectionLabel('关于')

          Column() {
            Row() {
              Text('版本')
                .fontSize(17)
                .fontColor(AppColors.text)
              Blank()
              Text(AppInfo.version)
                .fontSize(14)
                .fontColor(AppColors.textSecondary)
            }
            .width('100%')
            .height(58)
            .padding({ left: 18, right: 18 })
            .alignItems(VerticalAlign.Center)

            Divider()
              .strokeWidth(0.5)
              .color(AppColors.divider)
              .margin({ left: 18, right: 18 })

            Row() {
              Text('GitHub 源码')
                .fontSize(17)
                .fontColor(AppColors.text)
              Blank()
              Image($r('app.media.ic_chevron_right'))
                .width(18)
                .height(18)
                .fillColor(AppColors.textMuted)
            }
            .width('100%')
            .height(58)
            .padding({ left: 18, right: 12 })
            .alignItems(VerticalAlign.Center)
            .onClick(() => {
              this.openRepo();
            })
          }
          .width('100%')
          .backgroundColor(AppColors.surface)
          .borderRadius(24)

          Text('YuefanBox HarmonyOS · GPL-3.0')
            .fontSize(12)
            .fontColor(AppColors.textMuted)
            .width('100%')
            .textAlign(TextAlign.Center)
            .margin({ top: 28, bottom: 30 })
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
    .backgroundColor(AppColors.bg)
  }
}

