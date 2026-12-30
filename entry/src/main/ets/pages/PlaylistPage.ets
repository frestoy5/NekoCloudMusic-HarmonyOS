import { Playlist, PlaylistWithSongs, Song, emptyPlaylist } from '../model/Models';
import { NeteaseApi } from '../net/NeteaseApi';
import { AppStore } from '../store/AppStore';
import { PlayerController } from '../player/PlayerController';
import { formatCount, imageUrl } from '../util/Format';
import { promptAction } from '@kit.ArkUI';
import { SongRow } from '../components/SongRow';
import { MiniPlayer } from '../components/MiniPlayer';

@Component
export struct PlaylistPage {
  playlist: Playlist = emptyPlaylist();
  onBack: () => void = () => {};
  @State info: Playlist = emptyPlaylist();
  @State songs: Song[] = [];
  @State loading: boolean = true;
  @State error: string = '';
  @StorageLink('favorites') favorites: Song[] = [];

  aboutToAppear(): void {
    this.info = this.playlist;
    this.load();
  }

  private async load(): Promise<void> {
    this.loading = true;
    this.error = '';
    try {
      const result: PlaylistWithSongs = await NeteaseApi.playlistWithSongs(this.playlist.id);
      this.info = result.playlist;
      this.songs = result.songs;
    } catch (err) {
      this.error = '歌单加载失败，请检查网络后重试';
    }
    this.loading = false;
  }

  private isFavorite(songId: string): boolean {
    return this.favorites.some((song: Song): boolean => song.id === songId);
  }

  private toggleFavorite(song: Song): void {
    AppStore.toggleFavorite(song).then((added: boolean) => {
      promptAction.showToast({ message: added ? '已收藏' : '已取消收藏' });
    }).catch((err: Error) => {
      console.error('Failed to toggle favorite: ' + err.message);
    });
  }

  private playAll(): void {
    if (this.songs.length === 0) {
      promptAction.showToast({ message: '这个歌单暂时没有可播放的歌曲' });
      return;
    }
    PlayerController.get().setQueue(this.songs, 0);
    AppStorage.setOrCreate<boolean>('showPlayer', true);
  }

  private playSong(song: Song): void {
    const index: number = this.songs.findIndex((item: Song): boolean => item.id === song.id);
    if (index < 0) {
      return;
    }
    PlayerController.get().setQueue(this.songs, index);
    AppStorage.setOrCreate<boolean>('showPlayer', true);
  }

  @Builder
  Header() {
    Column() {
      Row() {
        Image(imageUrl(this.info.cover, 400))
          .width(96)
          .height(96)
          .borderRadius(16)
          .objectFit(ImageFit.Cover)
          .backgroundColor('#F4E7ED')
        Column() {
          Text(this.info.name)
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor('#2B2226')
            .maxLines(2)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
          Text((this.info.author.length > 0 ? this.info.author + ' · ' : '') +
            formatCount(this.info.playCount) + ' 播放')
            .fontSize(12)
            .fontColor('#9A8C91')
            .margin({ top: 6 })
          Text(this.songs.length.toString() + ' 首' +
            (this.songs.length >= 500 ? '（已加载前 500 首）' : ''))
            .fontSize(12)
            .fontColor('#B5A6AC')
            .margin({ top: 4 })
        }
        .layoutWeight(1)
        .margin({ left: 14 })
        .alignItems(HorizontalAlign.Start)
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)

      if (this.info.intro.length > 0) {
        Text(this.info.intro)
          .fontSize(12)
          .fontColor('#9A8C91')
          .lineHeight(18)
          .maxLines(3)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')
          .margin({ top: 12 })
      }

      Row() {
        Text('▶ 播放全部')
          .fontSize(14)
          .fontColor(Color.White)
          .fontWeight(FontWeight.Medium)
          .padding({ left: 18, right: 18, top: 9, bottom: 9 })
          .backgroundColor('#E4557A')
          .borderRadius(20)
          .onClick(() => {
            this.playAll();
          })
      }
      .width('100%')
      .margin({ top: 14, bottom: 6 })
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 8 })
    .alignItems(HorizontalAlign.Start)
  }

  build() {
    Column() {
      Row() {
        Text('‹')
          .fontSize(30)
          .fontColor('#2B2226')
          .padding({ left: 14, right: 12, top: 4, bottom: 4 })
          .onClick(() => {
            this.onBack();
          })
        Text(this.info.name.length > 0 ? this.info.name : '歌单')
          .fontSize(17)
          .fontWeight(FontWeight.Bold)
          .fontColor('#2B2226')
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .layoutWeight(1)
        Blank()
      }
      .width('100%')
      .height(52)
      .alignItems(VerticalAlign.Center)

      if (this.loading) {
        Column() {
          LoadingProgress()
            .width(42)
            .height(42)
            .color('#E4557A')
          Text('正在加载歌单')
            .fontSize(13)
            .fontColor('#B08B99')
            .margin({ top: 12 })
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else if (this.error.length > 0) {
        Column() {
          Text(this.error)
            .fontSize(14)
            .fontColor('#9A8C91')
          Text('重试')
            .fontSize(14)
            .fontColor('#E4557A')
            .padding({ left: 20, right: 20, top: 8, bottom: 8 })
            .backgroundColor('#FFEAF1')
            .borderRadius(16)
            .margin({ top: 14 })
            .onClick(() => {
              this.load();
            })
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        List() {
          ListItem() {
            this.Header()
          }
          if (this.songs.length === 0) {
            ListItem() {
              Text('这个歌单暂时没有可播放的歌曲')
                .fontSize(14)
                .fontColor('#9A8C91')
                .width('100%')
                .textAlign(TextAlign.Center)
                .padding({ top: 40, bottom: 40 })
            }
          }
          ForEach(this.songs, (song: Song, index: number) => {
            ListItem() {
              SongRow({
                song: song,
                index: index,
                favorite: this.isFavorite(song.id),
                onTap: (item: Song): void => {
                  this.playSong(item);
                },
                onFavorite: (item: Song): void => {
                  this.toggleFavorite(item);
                }
              })
            }
          }, (song: Song, index: number): string => song.id + '-' + index.toString())
        }
        .width('100%')
        .layoutWeight(1)
        .scrollBar(BarState.Off)
        .edgeEffect(EdgeEffect.Spring)
      }

      Column() {
        MiniPlayer()
      }
      .width('100%')
      .padding({ left: 12, right: 12, bottom: 8 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FFF7FB')
  }
}

