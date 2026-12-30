import { imageUrl } from '../util/Format';
import { Song } from '../model/Models';
import { PlayerController } from '../player/PlayerController';

@Component
export struct MiniPlayer {
  @StorageLink('currentSong') currentSong: Song | null = null;
  @StorageLink('isPlaying') isPlaying: boolean = false;
  @StorageLink('loadingSong') loadingSong: boolean = false;
  @StorageLink('showPlayer') showPlayer: boolean = false;

  build() {
    if (this.currentSong !== null) {
      Row() {
        Row() {
          Image(imageUrl(this.currentSong.cover, 120))
            .width(42)
            .height(42)
            .borderRadius(10)
            .objectFit(ImageFit.Cover)
            .backgroundColor('#F4E7ED')
          Column() {
            Text(this.currentSong.name)
              .fontSize(14)
              .fontColor('#2B2226')
              .fontWeight(FontWeight.Medium)
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
            Text(this.currentSong.artist)
              .fontSize(11)
              .fontColor('#9A8C91')
              .maxLines(1)
              .margin({ top: 2 })
          }
          .layoutWeight(1)
          .margin({ left: 10 })
          .alignItems(HorizontalAlign.Start)
        }
        .layoutWeight(1)
        .onClick(() => {
          AppStorage.setOrCreate<boolean>('showPlayer', true);
        })
        if (this.loadingSong) {
          LoadingProgress()
            .width(24)
            .height(24)
            .color('#E4557A')
            .margin({ left: 6, right: 6 })
        } else {
          Text(this.isPlaying ? '❚❚' : '▶')
            .fontSize(20)
            .fontColor('#E4557A')
            .padding({ left: 10, right: 10 })
            .onClick(() => {
              PlayerController.get().toggle();
            })
        }
        Text('⏭')
          .fontSize(20)
          .fontColor('#8E7F85')
          .padding({ left: 8, right: 6 })
          .onClick(() => {
            PlayerController.get().next(false);
          })
      }
      .width('100%')
      .height(58)
      .padding({ left: 12, right: 6 })
      .backgroundColor('#FFFFFF')
      .borderRadius(18)
      .shadow({ radius: 12, color: '#1AE4557A', offsetX: 0, offsetY: 4 })
      .alignItems(VerticalAlign.Center)
    }
  }
}

