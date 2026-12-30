import { Playlist, Song } from '../model/Models';
import { NeteaseApi } from '../net/NeteaseApi';
import { AppStore } from '../store/AppStore';
import { PlayerController } from '../player/PlayerController';
import { promptAction } from '@kit.ArkUI';
import { PlaylistCard } from './PlaylistCard';
import { SongRow } from './SongRow';

@Component
export struct HomeTab {
  @State playlists: Playlist[] = [];
  @State newSongs: Song[] = [];
  @State loading: boolean = true;
  @State error: string = '';
  @StorageLink('favorites') favorites: Song[] = [];
  onOpenPlaylist: (playlist: Playlist) => void = (playlist: Playlist) => {};

  aboutToAppear(): void {
    this.reload();
  }

  private async reload(): Promise<void> {
    this.loading = true;
    this.error = '';
    try {
      const playlists: Playlist[] = await NeteaseApi.recommendedPlaylists(12);
      const songs: Song[] = await NeteaseApi.newSongs(10);
      this.playlists = playlists;
      this.newSongs = songs;
    } catch (err) {
      this.error = '加载失败，请检查网络后重试';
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

  private playSong(song: Song): void {
    const index: number = this.newSongs.findIndex((item: Song): boolean => item.id === song.id);
    if (index < 0) {
      return;
    }
    PlayerController.get().setQueue(this.newSongs, index);
    AppStorage.setOrCreate<boolean>('showPlayer', true);
  }

  build() {
    Scroll() {
      Column() {
        Row() {
          Column() {
            Text('YuefanBox')
              .fontSize(28)
              .fontWeight(FontWeight.Bold)
              .fontColor('#2B2226')
            Text('听见，就是道理')
              .fontSize(12)
              .fontColor('#B08B99')
              .margin({ top: 2 })
          }
          .alignItems(HorizontalAlign.Start)
          Blank()
          Text('↻')
            .fontSize(24)
            .fontColor('#E4557A')
            .padding(8)
            .onClick(() => {
              this.reload();
            })
        }
        .width('100%')
        .margin({ top: 8, bottom: 12 })

        if (this.loading) {
          Column() {
            LoadingProgress()
              .width(44)
              .height(44)
              .color('#E4557A')
            Text('正在加载')
              .fontSize(13)
              .fontColor('#B08B99')
              .margin({ top: 12 })
          }
          .width('100%')
          .padding({ top: 60, bottom: 60 })
        } else if (this.error.length > 0) {
          Column() {
            Text('♪')
              .fontSize(44)
              .fontColor('#E9C9D4')
            Text(this.error)
              .fontSize(14)
              .fontColor('#9A8C91')
              .margin({ top: 12 })
            Text('点击重试')
              .fontSize(14)
              .fontColor('#E4557A')
              .padding({ left: 20, right: 20, top: 8, bottom: 8 })
              .backgroundColor('#FFEAF1')
              .borderRadius(16)
              .margin({ top: 16 })
              .onClick(() => {
                this.reload();
              })
          }
          .width('100%')
          .padding({ top: 50, bottom: 50 })
        } else {
          Row() {
            Text('推荐歌单')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor('#2B2226')
            Blank()
            Text('更多')
              .fontSize(12)
              .fontColor('#B5A6AC')
          }
          .width('100%')
          .margin({ bottom: 12 })

          Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.SpaceBetween }) {
            ForEach(this.playlists, (playlist: Playlist) => {
              Column() {
                PlaylistCard({
                  playlist: playlist,
                  onTap: (item: Playlist): void => {
                    this.onOpenPlaylist(item);
                  }
                })
              }
              .width('48%')
              .margin({ bottom: 16 })
            }, (playlist: Playlist): string => playlist.id)
          }
          .width('100%')

          Row() {
            Text('新歌速递')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor('#2B2226')
          }
          .width('100%')
          .margin({ top: 8, bottom: 4 })

          Column() {
            ForEach(this.newSongs, (song: Song, index: number) => {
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
            }, (song: Song, index: number): string => song.id + '-' + index.toString())
          }
          .width('100%')
          .backgroundColor('#FFFFFF')
          .borderRadius(16)
          .padding({ top: 4, bottom: 4 })
        }
      }
      .width('100%')
      .padding({ left: 16, right: 16, bottom: 16 })
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Off)
    .edgeEffect(EdgeEffect.Spring)
  }
}

