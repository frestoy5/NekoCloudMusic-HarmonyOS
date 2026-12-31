import { Playlist, PlaylistWithSongs, Song, emptyPlaylist } from '../model/Models';
import { MusicApi } from '../net/MusicApi';
import { AppStore } from '../store/AppStore';
import { PlayerController } from '../player/PlayerController';
import { formatCount, imageUrl } from '../util/Format';
import { promptAction } from '@kit.ArkUI';
import {
  C_BG,
  C_CARD,
  C_FILL_SOFT,
  C_ON_ACCENT,
  C_RED,
  C_TEXT,
  C_TEXT_SUB,
  C_TEXT_WEAK
} from '../theme/Theme';
import { I_CHEVRON_LEFT, I_ERROR, I_MUSIC, I_PLAY, I_SHUFFLE } from '../theme/Icons';
import { CircleIconButton } from '../components/CircleIconButton';
import { IconGlyph } from '../components/IconGlyph';
import { SectionHeader } from '../components/SectionHeader';
import { SongRow } from '../components/SongRow';
import { fadeAppear } from '../theme/Motion';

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
      const result: PlaylistWithSongs = await MusicApi.playlistWithSongs(this.playlist);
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
          .width(112)
          .height(112)
          .borderRadius(16)
          .objectFit(ImageFit.Cover)
          .backgroundColor(C_FILL_SOFT)
        Column() {
          Text(this.info.name)
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor(C_TEXT)
            .maxLines(2)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
          if (this.info.author.length > 0) {
            Text(this.info.author)
              .fontSize(12)
              .fontColor(C_TEXT_SUB)
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .margin({ top: 6 })
          }
          Row() {
            IconGlyph({ symbol: I_PLAY, iconSize: 12, color: C_TEXT_SUB })
            Text(formatCount(this.info.playCount) + ' 次播放')
              .fontSize(12)
              .fontColor(C_TEXT_SUB)
              .margin({ left: 4 })
            Text('· ' + this.songs.length.toString() + ' 首')
              .fontSize(12)
              .fontColor(C_TEXT_SUB)
              .margin({ left: 6 })
          }
          .margin({ top: 6 })
          .alignItems(VerticalAlign.Center)
        }
        .layoutWeight(1)
        .margin({ left: 14 })
        .alignItems(HorizontalAlign.Start)
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 4 })
      .alignItems(VerticalAlign.Center)

      if (this.info.intro.length > 0) {
        Text(this.info.intro)
          .fontSize(12)
          .fontColor(C_TEXT_SUB)
          .lineHeight(18)
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')
          .padding({ left: 16, right: 16 })
          .margin({ top: 12 })
      }

      Row() {
        Button() {
          Row() {
            IconGlyph({ symbol: I_PLAY, iconSize: 16, color: C_ON_ACCENT })
            Text('播放全部')
              .fontSize(14)
              .fontColor(C_ON_ACCENT)
              .fontWeight(FontWeight.Medium)
              .margin({ left: 6 })
          }
          .alignItems(VerticalAlign.Center)
        }
        .height(42)
        .padding({ left: 16, right: 18 })
        .backgroundColor(C_RED)
        .borderRadius(21)
        .onClick(() => {
          this.playAll();
        })

        Button() {
          Row() {
            IconGlyph({ symbol: I_SHUFFLE, iconSize: 16, color: C_TEXT })
            Text('随机播放')
              .fontSize(14)
              .fontColor(C_TEXT)
              .fontWeight(FontWeight.Medium)
              .margin({ left: 6 })
          }
          .alignItems(VerticalAlign.Center)
        }
        .height(42)
        .padding({ left: 16, right: 18 })
        .backgroundColor(C_CARD)
        .borderRadius(21)
        .margin({ left: 10 })
        .onClick(() => {
          this.playRandom();
        })
      }
      .width('100%')
      .padding({ left: 16, right: 16 })
      .margin({ top: 14 })
    }
    .width('100%')
  }

  build() {
    Column() {
      Row() {
        CircleIconButton({
          icon: I_CHEVRON_LEFT,
          iconSize: 22,
          buttonSize: 40,
          onTap: () => {
            this.onBack();
          }
        })
        Text('歌单')
          .fontSize(17)
          .fontWeight(FontWeight.Medium)
          .fontColor(C_TEXT)
          .margin({ left: 10 })
        Blank()
      }
      .width('100%')
      .height(52)
      .padding({ left: 12, right: 14 })
      .alignItems(VerticalAlign.Center)

      if (this.loading) {
        Column({ space: 12 }) {
          LoadingProgress()
            .width(36)
            .height(36)
            .color(C_RED)
          Text('正在加载歌单')
            .fontSize(14)
            .fontColor(C_TEXT_SUB)
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else if (this.error.length > 0) {
        Column({ space: 12 }) {
          IconGlyph({ symbol: I_ERROR, iconSize: 40, color: C_TEXT_WEAK })
          Text(this.error)
            .fontSize(14)
            .fontColor(C_TEXT_SUB)
          Button('重试')
            .height(38)
            .fontSize(14)
            .fontColor(C_ON_ACCENT)
            .backgroundColor(C_RED)
            .borderRadius(19)
            .padding({ left: 21, right: 21 })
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
          .transition(fadeAppear())
          if (this.songs.length > 0) {
            ListItem() {
              SectionHeader({ title: '歌曲' })
            }
          }
          if (this.songs.length === 0) {
            ListItem() {
              Column({ space: 10 }) {
                IconGlyph({ symbol: I_MUSIC, iconSize: 38, color: C_TEXT_WEAK })
                Text('这个歌单暂时没有可播放的歌曲')
                  .fontSize(14)
                  .fontColor(C_TEXT_SUB)
              }
              .width('100%')
              .padding({ top: 46, bottom: 46 })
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
            Row().width('100%').height(110)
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
    .backgroundColor(C_BG)
  }
}
