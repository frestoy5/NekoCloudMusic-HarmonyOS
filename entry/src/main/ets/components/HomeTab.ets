import { Playlist, Song } from '../model/Models';
import { NeteaseApi } from '../net/NeteaseApi';
import { MusicApi } from '../net/MusicApi';
import { SOURCE_KUWO, SOURCE_QQ } from '../model/Source';
import { PlayerController } from '../player/PlayerController';
import { promptAction } from '@kit.ArkUI';
import {
  C_FILL_SOFT,
  C_ON_ACCENT,
  C_RED,
  C_TEXT,
  C_TEXT_SUB,
  C_TEXT_WEAK
} from '../theme/Theme';
import { I_ERROR } from '../theme/Icons';
import { IconGlyph } from './IconGlyph';
import { SectionHeader } from './SectionHeader';
import { SongCard } from './SongCard';
import { PlaylistCard } from './PlaylistCard';
import { SearchTopBar } from './SearchTopBar';
import { curves } from '@kit.ArkUI';
import { fadeAppear, tabAppear } from '../theme/Motion';

/** 首页：Android 版的分区顺序（每日推荐 / 直播暂未接入），视觉照 lxmusic。 */
@Component
export struct HomeTab {
  onOpenPlaylist: (playlist: Playlist) => void = (playlist: Playlist) => {};
  onSearch: (keyword: string) => void = (keyword: string) => {};
  @State loading: boolean = true;
  @State error: string = '';
  @State hotWords: string[] = [];
  @State hotSongs: Song[] = [];
  @State newSongs: Song[] = [];
  @State playlists: Playlist[] = [];
  @State qqPlaylists: Playlist[] = [];
  @State kuwoPlaylists: Playlist[] = [];
  @State refreshingPlaylists: boolean = false;
  @State homeTab: number = 0;
  private loadToken: number = 0;

  aboutToAppear(): void {
    this.load();
  }

  private isEmpty(): boolean {
    return this.hotWords.length === 0 && this.hotSongs.length === 0 &&
      this.newSongs.length === 0 && this.playlists.length === 0 &&
      this.qqPlaylists.length === 0 && this.kuwoPlaylists.length === 0;
  }

  private async load(): Promise<void> {
    this.loadToken += 1;
    const token: number = this.loadToken;
    this.loading = true;
    this.error = '';
    const hotWordPromise: Promise<string[]> = NeteaseApi.hotSearch().catch((err: Error): string[] => {
      console.error('hotSearch failed: ' + err.message);
      return [];
    });
    const hotSongPromise: Promise<Song[]> = NeteaseApi.playlistWithSongs('3778678', 8)
      .then((result) => result.songs)
      .catch((err: Error): Song[] => {
        console.error('hot rank failed: ' + err.message);
        return [];
      });
    const newSongPromise: Promise<Song[]> = NeteaseApi.newSongs(12).catch((err: Error): Song[] => {
      console.error('newSongs failed: ' + err.message);
      return [];
    });
    const playlistPromise: Promise<Playlist[]> = NeteaseApi.recommendedPlaylists(24).catch((err: Error): Playlist[] => {
      console.error('recommendedPlaylists failed: ' + err.message);
      return [];
    });
    const qqPromise: Promise<Playlist[]> = MusicApi.recommendedPlaylists(SOURCE_QQ, 24).catch((err: Error): Playlist[] => {
      return [];
    });
    const kuwoPromise: Promise<Playlist[]> = MusicApi.recommendedPlaylists(SOURCE_KUWO, 24).catch((err: Error): Playlist[] => {
      return [];
    });
    try {
      this.hotWords = await hotWordPromise;
      this.hotSongs = await hotSongPromise;
      this.newSongs = await newSongPromise;
      this.playlists = await playlistPromise;
      this.qqPlaylists = await qqPromise;
      this.kuwoPlaylists = await kuwoPromise;
      if (token !== this.loadToken) {
        return;
      }
      if (this.isEmpty()) {
        this.error = '暂时加载不到推荐内容，请检查网络后重试';
      }
    } catch (err) {
      if (token === this.loadToken) {
        this.error = '暂时加载不到推荐内容，请检查网络后重试';
      }
    }
    if (token === this.loadToken) {
      this.loading = false;
    }
  }

  private playAll(songs: Song[]): void {
    if (songs.length === 0) {
      return;
    }
    PlayerController.get().setQueue(songs, 0);
  }

  private playFrom(songs: Song[], index: number): void {
    if (songs.length === 0) {
      return;
    }
    PlayerController.get().setQueue(songs, index);
  }

  private async refreshPlaylists(): Promise<void> {
    if (this.refreshingPlaylists) {
      return;
    }
    this.refreshingPlaylists = true;
    try {
      const next: Playlist[] = await NeteaseApi.recommendedPlaylists(24);
      this.playlists = next;
      this.qqPlaylists = await MusicApi.recommendedPlaylists(SOURCE_QQ, 24);
      this.kuwoPlaylists = await MusicApi.recommendedPlaylists(SOURCE_KUWO, 24);
      promptAction.showToast({ message: '已换一批' });
    } catch (err) {
      promptAction.showToast({ message: '换一批失败，请稍后再试' });
    }
    this.refreshingPlaylists = false;
  }

  @Builder
  EmptyOrError() {
    Column({ space: 12 }) {
      IconGlyph({ symbol: I_ERROR, iconSize: 36, color: C_TEXT_WEAK })
      Text(this.error.length > 0 ? this.error : '暂时没有内容')
        .fontSize(14)
        .fontColor(C_TEXT_SUB)
        .textAlign(TextAlign.Center)
        .width('80%')
      Button('重试')
        .height(38)
        .fontSize(14)
        .fontColor(C_ON_ACCENT)
        .backgroundColor(C_RED)
        .borderRadius(19)
        .padding({ left: 22, right: 22 })
        .onClick(() => {
          this.load();
        })
    }
    .width('100%')
    .layoutWeight(1)
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }

  build() {
    Column() {
      SearchTopBar({
        onOpenSearch: (): void => {
          this.onSearch('');
        },
        onRefresh: (): void => {
          this.load();
        }
      })

      Scroll() {
        Row({ space: 8 }) {
          ForEach(['精选', '歌单', '新歌', '热搜'], (label: string, index: number) => {
            Text(label)
              .fontSize(13.5)
              .fontWeight(this.homeTab === index ? FontWeight.Medium : FontWeight.Normal)
              .fontColor(this.homeTab === index ? '#FFFFFF' : C_TEXT)
              .padding({ left: 16, right: 16, top: 8, bottom: 8 })
              .backgroundColor(this.homeTab === index ? '#0B0B0C' : '#FFFFFF')
              .borderRadius(18)
              .onClick(() => {
                animateTo({ duration: 220, curve: curves.springMotion(0.35, 0.9) }, () => {
                  this.homeTab = index;
                });
              })
          }, (label: string): string => label)
        }
        .padding({ left: 16, right: 16 })
      }
      .width('100%')
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
      .margin({ top: 8 })

      if (this.loading) {
      Column({ space: 12 }) {
        LoadingProgress()
          .width(34)
          .height(34)
          .color(C_RED)
        Text('正在加载首页…')
          .fontSize(14)
          .fontColor(C_TEXT_SUB)
      }
      .width('100%')
      .layoutWeight(1)
      .justifyContent(FlexAlign.Center)
    } else if (this.isEmpty()) {
      this.EmptyOrError()
    } else {
      Scroll() {
        Column() {
          if (this.homeTab === 3 && this.hotWords.length > 0) {
            SectionHeader({ title: '热门搜索' })
            Scroll() {
              Row({ space: 8 }) {
                ForEach(this.hotWords, (word: string) => {
                  Row() {
                    Text(word)
                      .fontSize(13)
                      .fontColor(C_TEXT)
                      .maxLines(1)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                  }
                  .padding({ left: 14, right: 14, top: 7, bottom: 7 })
                  .backgroundColor(C_FILL_SOFT)
                  .borderRadius(18)
                  .onClick(() => {
                    this.onSearch(word);
                  })
                }, (word: string): string => word)
              }
              .padding({ left: 16, right: 16 })
            }
            .scrollable(ScrollDirection.Horizontal)
            .scrollBar(BarState.Off)
            .width('100%')
            .edgeEffect(EdgeEffect.Spring)
          }

          if ((this.homeTab === 0) && this.hotSongs.length > 0) {
            SectionHeader({
              title: '热门榜单',
              showPlay: true,
              onPlay: (): void => {
                this.playAll(this.hotSongs);
              }
            })
            Scroll() {
              Row({ space: 10 }) {
                ForEach(this.hotSongs, (song: Song, index: number) => {
                  SongCard({
                    song: song,
                    cardWidth: 168,
                    onTap: (): void => {
                      this.playFrom(this.hotSongs, index);
                    }
                  })
                }, (song: Song, index: number): string => song.id + '-' + index.toString())
              }
              .padding({ left: 16, right: 16 })
            }
            .scrollable(ScrollDirection.Horizontal)
            .scrollBar(BarState.Off)
            .width('100%')
            .edgeEffect(EdgeEffect.Spring)
          }

          if ((this.homeTab === 0 || this.homeTab === 2) && this.newSongs.length > 0) {
            SectionHeader({
              title: '新歌速递',
              showPlay: true,
              onPlay: (): void => {
                this.playAll(this.newSongs);
              }
            })
            Scroll() {
              Row({ space: 10 }) {
                ForEach(this.newSongs, (song: Song, index: number) => {
                  SongCard({
                    song: song,
                    cardWidth: 168,
                    onTap: (): void => {
                      this.playFrom(this.newSongs, index);
                    }
                  })
                }, (song: Song, index: number): string => song.id + '-' + index.toString())
              }
              .padding({ left: 16, right: 16 })
            }
            .scrollable(ScrollDirection.Horizontal)
            .scrollBar(BarState.Off)
            .width('100%')
            .edgeEffect(EdgeEffect.Spring)
          }

          if ((this.homeTab === 0 || this.homeTab === 1) && this.playlists.length > 0) {
            SectionHeader({
              title: '推荐歌单',
              actionText: this.refreshingPlaylists ? '加载中…' : '换一批',
              onRefresh: (): void => {
                this.refreshPlaylists();
              }
            })
            Scroll() {
              Row({ space: 10 }) {
                ForEach(this.playlists, (playlist: Playlist) => {
                  PlaylistCard({
                    playlist: playlist,
                    cardWidth: 132,
                    onTap: (item: Playlist): void => {
                      this.onOpenPlaylist(item);
                    }
                  })
                }, (playlist: Playlist): string => playlist.id)
              }
              .padding({ left: 16, right: 16 })
            }
            .scrollable(ScrollDirection.Horizontal)
            .scrollBar(BarState.Off)
            .width('100%')
            .edgeEffect(EdgeEffect.Spring)
          }

          if ((this.homeTab === 0 || this.homeTab === 1) && this.qqPlaylists.length > 0) {
            SectionHeader({ title: 'QQ 音乐歌单' })
            Scroll() {
              Row({ space: 10 }) {
                ForEach(this.qqPlaylists, (playlist: Playlist) => {
                  PlaylistCard({
                    playlist: playlist,
                    cardWidth: 132,
                    onTap: (item: Playlist): void => {
                      this.onOpenPlaylist(item);
                    }
                  })
                }, (playlist: Playlist): string => playlist.id)
              }
              .padding({ left: 16, right: 16 })
            }
            .scrollable(ScrollDirection.Horizontal)
            .scrollBar(BarState.Off)
            .width('100%')
            .edgeEffect(EdgeEffect.Spring)
          }

          if ((this.homeTab === 0 || this.homeTab === 1) && this.kuwoPlaylists.length > 0) {
            SectionHeader({ title: '酷我歌单' })
            Scroll() {
              Row({ space: 10 }) {
                ForEach(this.kuwoPlaylists, (playlist: Playlist) => {
                  PlaylistCard({
                    playlist: playlist,
                    cardWidth: 132,
                    onTap: (item: Playlist): void => {
                      this.onOpenPlaylist(item);
                    }
                  })
                }, (playlist: Playlist): string => playlist.id)
              }
              .padding({ left: 16, right: 16 })
            }
            .scrollable(ScrollDirection.Horizontal)
            .scrollBar(BarState.Off)
            .width('100%')
            .edgeEffect(EdgeEffect.Spring)
          }

          Row().height(180)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
      }
      .width('100%')
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring)
    }
    }
    .width('100%')
    .height('100%')
  }
}
