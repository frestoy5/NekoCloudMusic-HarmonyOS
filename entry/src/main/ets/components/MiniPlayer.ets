import { imageUrl } from '../util/Format';
import { Song } from '../model/Models';
import { PlayerController } from '../player/PlayerController';
import { AppColors } from '../theme/Theme';

@Component
export struct MiniPlayer {
  @StorageLink('currentSong') currentSong: Song | null = null;
  @StorageLink('isPlaying') isPlaying: boolean = false;
  @StorageLink('loadingSong') loadingSong: boolean = false;
  @StorageLink('positionMs') positionMs: number = 0;
  @StorageLink('durationMs') durationMs: number = 0;

  private progressPercent(): string {
    if (this.durationMs <= 0) {
      return '0%';
    }
    let percent: number = this.positionMs / this.durationMs * 100;
    if (percent < 0) {
      percent = 0;
    }
    if (percent > 100) {
      percent = 100;
    }
    return percent.toFixed(1) + '%';
  }

  private openPlayer(): void {
    AppStorage.setOrCreate<boolean>('showPlayer', true);
  }

  private openQueue(): void {
    AppStorage.setOrCreate<boolean>('showQueue', true);
    AppStorage.setOrCreate<boolean>('showPlayer', true);
  }

  build() {
    if (this.currentSong !== null) {
      Column() {
        Row() {
          Row() {
            Image(imageUrl(this.currentSong.cover, 160))
              .width(46)
              .height(46)
              .borderRadius(12)
              .objectFit(ImageFit.Cover)
              .backgroundColor(AppColors.surfaceAlt)
            Column() {
              Text(this.currentSong.name)
                .fontSize(16)
                .fontWeight(FontWeight.Medium)
                .fontColor(AppColors.text)
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
              Text(this.currentSong.artist)
                .fontSize(13)
                .fontColor(AppColors.textSecondary)
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
                .margin({ top: 2 })
            }
            .layoutWeight(1)
            .margin({ left: 10 })
            .alignItems(HorizontalAlign.Start)
          }
          .layoutWeight(1)
          .onClick(() => {
            this.openPlayer();
          })

          Row() {
            if (this.loadingSong) {
              LoadingProgress()
                .width(22)
                .height(22)
                .color(AppColors.primary)
            } else {
              Image(this.isPlaying ? $r('app.media.ic_pause') : $r('app.media.ic_play_arrow'))
                .width(28)
                .height(28)
                .fillColor(AppColors.text)
            }
          }
          .width(44)
          .height(44)
          .justifyContent(FlexAlign.Center)
          .alignItems(VerticalAlign.Center)
          .onClick(() => {
            PlayerController.get().toggle();
          })

          Row() {
            Image($r('app.media.ic_skip_next'))
              .width(24)
              .height(24)
              .fillColor(AppColors.textSecondary)
          }
          .width(40)
          .height(44)
          .justifyContent(FlexAlign.Center)
          .alignItems(VerticalAlign.Center)
          .onClick(() => {
            PlayerController.get().next(false);
          })

          Row() {
            Image($r('app.media.ic_queue_music'))
              .width(24)
              .height(24)
              .fillColor(AppColors.textSecondary)
          }
          .width(40)
          .height(44)
          .justifyContent(FlexAlign.Center)
          .alignItems(VerticalAlign.Center)
          .onClick(() => {
            this.openQueue();
          })
        }
        .width('100%')
        .height(72)
        .padding({ left: 10, right: 4 })
        .alignItems(VerticalAlign.Center)

        Stack({ alignContent: Alignment.Start }) {
          Row()
            .width('100%')
            .height(2)
            .backgroundColor('#14000000')
          Row()
            .width(this.progressPercent())
            .height(2)
            .backgroundColor(AppColors.primary)
        }
        .width('100%')
        .height(2)
      }
      .width('100%')
      .backgroundColor('#B3FFFFFF')
      .backgroundBlurStyle(BlurStyle.Regular)
      .borderRadius(36)
      .clip(true)
      .shadow({ radius: 26, color: '#1A000000', offsetX: 0, offsetY: 10 })
      .margin({ left: 14, right: 14, bottom: 10 })
    }
  }
}
