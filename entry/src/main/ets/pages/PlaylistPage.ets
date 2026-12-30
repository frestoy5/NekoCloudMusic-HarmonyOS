import { Playlist, PlaylistWithSongs, Song, emptyPlaylist } from '../model/Models';
import { NeteaseApi } from '../net/NeteaseApi';
import { AppStore } from '../store/AppStore';
import { PlayerController } from '../player/PlayerController';
import { formatCount, imageUrl } from '../util/Format';
import { promptAction } from '@kit.ArkUI';
import { AppColors } from '../theme/Theme';
import { CircleIconButton } from '../components/CircleIconButton';
import { SectionHeader } from '../components/SectionHeader';
import { SongRow } from '../components/SongRow';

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
    PlayerController.get().setMode(0);
    PlayerController.get().setQueue(this.songs, 0);
    AppStorage.setOrCreate<boolean>('showPlayer', true);
  }

  private playRandom(): void {
    if (this.songs.length === 0) {
      promptAction.showToast({ message: '这个歌单暂时没有可播放的歌曲' });
      return;
    }
    PlayerController.get().setMode(2);
    const index: number = Math.floor(Math.random() * this.songs.length);
    PlayerController.get().setQueue(this.songs, index);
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
        Image(imageUrl(this.info.cover, 600))
          .width(120)
          .height(120)
          .borderRadius(24)
          .objectFit(ImageFit.Cover)
          .backgroundColor(AppColors.surfaceAlt)
          .shadow({ radius: 20, color: '#1F000000', offsetX: 0, offsetY: 8 })
        Column() {
          Text(this.info.name)
            .fontSize(22)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.text)
            .maxLines(2)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
          if (this.info.author.length > 0) {
            Text(this.info.author)
              .fontSize(13)
              .fontColor(AppColors.textSecondary)
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .margin({ top: 8 })
          }
          Row() {
            Image($r('app.media.ic_play_arrow'))
              .width(13)
              .height(13)
              .fillColor(AppColors.textSecondary)
            Text(formatCount(this.info.playCount) + ' 次播放')
              .fontSize(13)
              .fontColor(AppColors.textSecondary)
              .margin({ left: 4 })
            Text('· ' + this.songs.length.toString() + ' 首')
              .fontSize(13)
              .fontColor(AppColors.textSecondary)
              .margin({ left: 6 })
          }
          .margin({ top: 6 })
          .alignItems(VerticalAlign.Center)
        }
        .layoutWeight(1)
        .margin({ left: 16 })
        .alignItems(HorizontalAlign.Start)
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 8 })
      .alignItems(VerticalAlign.Center)

      if (this.info.intro.length > 0) {
        Text(this.info.intro)
          .fontSize(13)
          .fontColor(AppColors.textSecondary)
          .lineHeight(19)
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')
          .padding({ left: 20, right: 20 })
          .margin({ top: 14 })
      }

      Row() {
        Button() {
          Row() {
            Image($r('app.media.ic_play_arrow'))
              .width(18)
              .height(18)
              .fillColor('#FFFFFF')
            Text('播放全部')
              .fontSize(15)
              .fontColor('#FFFFFF')
              .fontWeight(FontWeight.Medium)
              .margin({ left: 6 })
          }
          .alignItems(VerticalAlign.Center)
        }
        .height(44)
        .padding({ left: 18, right: 20 })
        .backgroundColor(AppColors.primary)
        .borderRadius(22)
        .onClick(() => {
          this.playAll();
        })

        Button() {
          Row() {
            Image($r('app.media.ic_shuffle'))
              .width(18)
              .height(18)
              .fillColor(AppColors.text)
            Text('随机播放')
              .fontSize(15)
              .fontColor(AppColors.text)
              .fontWeight(FontWeight.Medium)
              .margin({ left: 6 })
          }
          .alignItems(VerticalAlign.Center)
        }
        .height(44)
        .padding({ left: 18, right: 20 })
        .backgroundColor(AppColors.surface)
        .borderRadius(22)
        .margin({ left: 10 })
        .onClick(() => {
          this.playRandom();
        })
      }
      .width('100%')
      .padding({ left: 20, right: 20 })
      .margin({ top: 16 })
    }
    .width('100%')
  }

  build() {
    Column() {
      Row() {
        CircleIconButton({
          icon: $r('app.media.ic_chevron_left'),
          bgColor: '#E6FFFFFF',
          buttonSize: 42,
          iconSize: 24,
          onTap: () => {
            this.onBack();
          }
        })
        Text('歌单')
          .fontSize(17)
          .fontWeight(FontWeight.Medium)
          .fontColor(AppColors.text)
          .margin({ left: 12 })
        Blank()
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 12, bottom: 4 })
      .alignItems(VerticalAlign.Center)

      if (this.loading) {
        Column() {
          LoadingProgress()
            .width(40)
            .height(40)
            .color(AppColors.primary)
          Text('正在加载歌单')
            .fontSize(14)
            .fontColor(AppColors.textSecondary)
            .margin({ top: 12 })
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else if (this.error.length > 0) {
        Column() {
          Image($r('app.media.ic_error_outline'))
            .width(44)
            .height(44)
            .fillColor(AppColors.textMuted)
          Text(this.error)
            .fontSize(14)
            .fontColor(AppColors.textSecondary)
            .margin({ top: 12 })
          Text('重试')
            .fontSize(14)
            .fontColor('#FFFFFF')
            .backgroundColor(AppColors.primary)
            .padding({ left: 20, right: 20, top: 8, bottom: 8 })
            .borderRadius(18)
            .margin({ top: 16 })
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
          if (this.songs.length > 0) {
            ListItem() {
              SectionHeader({ title: '歌曲' })
            }
          }
          if (this.songs.length === 0) {
            ListItem() {
              Column() {
                Image($r('app.media.ic_music_note'))
                  .width(40)
                  .height(40)
                  .fillColor(AppColors.textMuted)
                Text('这个歌单暂时没有可播放的歌曲')
                  .fontSize(14)
                  .fontColor(AppColors.textSecondary)
                  .margin({ top: 12 })
              }
              .width('100%')
              .padding({ top: 50, bottom: 50 })
              .justifyContent(FlexAlign.Center)
            }
          }
          ForEach(this.songs, (song: Song, index: number) => {
            ListItem() {
              SongRow({
                song: song,
                favorite: this.isFavorite(song.id),
                showDivider: index < this.songs.length - 1,
                onTap: (item: Song): void => {
                  this.playSong(item);
                },
                onFavorite: (item: Song): void => {
                  this.toggleFavorite(item);
                }
              })
            }
          }, (song: Song, index: number): string => song.id + '-' + index.toString())

          ListItem() {
            Row()
              .width('100%')
              .height(120)
          }
        }
        .width('100%')
        .layoutWeight(1)
        .scrollBar(BarState.Off)
        .edgeEffect(EdgeEffect.Spring)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppColors.bg)
  }
}

