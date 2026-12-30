import { Playlist, Song } from '../model/Models';
import { NeteaseApi } from '../net/NeteaseApi';
import { AppStore } from '../store/AppStore';
import { PlayerController } from '../player/PlayerController';
import { promptAction } from '@kit.ArkUI';
import { AppColors } from '../theme/Theme';
import { CircleIconButton } from './CircleIconButton';
import { FeatureCard } from './FeatureCard';
import { PlaylistCard } from './PlaylistCard';
import { SectionHeader } from './SectionHeader';
import { SongRow } from './SongRow';

const FEATURE_ROW_LIMIT: number = 5;

@Component
export struct HomeTab {
  @State playlists: Playlist[] = [];
  @State newSongs: Song[] = [];
  @State hot: string[] = [];
  @State loading: boolean = true;
  @State error: string = '';
  @State filter: number = 0;
  @StorageLink('favorites') favorites: Song[] = [];
  onOpenPlaylist: (playlist: Playlist) => void = (playlist: Playlist) => {};
  onSearch: (keyword: string) => void = (keyword: string) => {};
  onOpenSettings: () => void = () => {};

  aboutToAppear(): void {
    this.reload();
  }

  private async reload(): Promise<void> {
    this.loading = true;
    this.error = '';
    const playlistsPromise: Promise<Playlist[]> = NeteaseApi.recommendedPlaylists(12);
    const songsPromise: Promise<Song[]> = NeteaseApi.newSongs(12);
    const hotPromise: Promise<string[]> = NeteaseApi.hotSearch();
    let gotSomething: boolean = false;
    try {
      this.playlists = await playlistsPromise;
      gotSomething = gotSomething || this.playlists.length > 0;
    } catch (err) {
      console.error('Failed to load recommended playlists: ' + JSON.stringify(err));
    }
    try {
      this.newSongs = await songsPromise;
      gotSomething = gotSomething || this.newSongs.length > 0;
    } catch (err) {
      console.error('Failed to load new songs: ' + JSON.stringify(err));
    }
    try {
      const hots: string[] = await hotPromise;
      this.hot = hots.slice(0, 10);
      gotSomething = gotSomething || this.hot.length > 0;
    } catch (err) {
      console.error('Failed to load hot search: ' + JSON.stringify(err));
    }
    if (!gotSomething) {
      this.error = '加载失败，请检查网络后重试';
    }
    this.loading = false;
  }

  private async refreshPlaylists(): Promise<void> {
    try {
      this.playlists = await NeteaseApi.recommendedPlaylists(12);
      promptAction.showToast({ message: '已换一批' });
    } catch (err) {
      promptAction.showToast({ message: '刷新失败，请稍后重试' });
    }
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

  private playAllNew(): void {
    if (this.newSongs.length === 0) {
      promptAction.showToast({ message: '新歌列表还没有加载好' });
      return;
    }
    PlayerController.get().setQueue(this.newSongs, 0);
    AppStorage.setOrCreate<boolean>('showPlayer', true);
  }

  private playNewSong(song: Song): void {
    const index: number = this.newSongs.findIndex((item: Song): boolean => item.id === song.id);
    if (index < 0) {
      return;
    }
    PlayerController.get().setQueue(this.newSongs, index);
    AppStorage.setOrCreate<boolean>('showPlayer', true);
  }

  private openFirstPlaylist(): void {
    if (this.playlists.length > 0) {
      this.onOpenPlaylist(this.playlists[0]);
    }
  }

  @Builder
  FilterChip(index: number, icon: Resource, label: string) {
    Row() {
      Image(icon)
        .width(16)
        .height(16)
        .fillColor(this.filter === index ? '#FFFFFF' : AppColors.textSecondary)
      Text(label)
        .fontSize(15)
        .fontColor(this.filter === index ? '#FFFFFF' : AppColors.text)
        .margin({ left: 6 })
    }
    .height(42)
    .padding({ left: 16, right: 16 })
    .backgroundColor(this.filter === index ? AppColors.chipSelected : AppColors.surface)
    .borderRadius(21)
    .margin({ right: 10 })
    .shadow({ radius: 10, color: '#0F000000', offsetX: 0, offsetY: 2 })
    .alignItems(VerticalAlign.Center)
    .onClick(() => {
      this.filter = index;
    })
  }

  @Builder
  EmptyCard(message: string) {
    Column() {
      Image($r('app.media.ic_music_note'))
        .width(40)
        .height(40)
        .fillColor(AppColors.textMuted)
      Text(message)
        .fontSize(14)
        .fontColor(AppColors.textSecondary)
        .margin({ top: 12 })
    }
    .width('100%')
    .padding({ top: 36, bottom: 36 })
    .backgroundColor(AppColors.surface)
    .borderRadius(24)
    .margin({ top: 20 })
  }

  @Builder
  SearchEntry() {
    Row() {
      Row() {
        Image($r('app.media.ic_search'))
          .width(20)
          .height(20)
          .fillColor(AppColors.textSecondary)
        Text('搜索歌曲、歌手、歌单')
          .fontSize(16)
          .fontColor(AppColors.textSecondary)
          .margin({ left: 10 })
          .layoutWeight(1)
      }
      .width('100%')
      .height(52)
      .padding({ left: 18, right: 18 })
      .backgroundColor(AppColors.surface)
      .borderRadius(26)
      .shadow({ radius: 14, color: '#12000000', offsetX: 0, offsetY: 4 })
      .alignItems(VerticalAlign.Center)
      .onClick(() => {
        this.onSearch('');
      })
    }
    .width('100%')
    .padding({ left: 20, right: 20 })
    .margin({ top: 16 })
  }

  @Builder
  HomeHeader() {
    Row() {
      Text('首页')
        .fontSize(34)
        .fontWeight(FontWeight.Bold)
        .fontColor(AppColors.text)
      Blank()
      CircleIconButton({
        icon: $r('app.media.ic_settings'),
        bgColor: '#E6FFFFFF',
        buttonSize: 44,
        iconSize: 22,
        onTap: () => {
          this.onOpenSettings();
        }
      })
      CircleIconButton({
        icon: $r('app.media.ic_search'),
        bgColor: '#E6FFFFFF',
        buttonSize: 44,
        iconSize: 22,
        onTap: () => {
          this.onSearch('');
        }
      })
        .margin({ left: 10 })
    }
    .width('100%')
    .padding({ left: 20, right: 16, top: 18 })
    .alignItems(VerticalAlign.Center)
  }

  build() {
    Scroll() {
      Column() {
        this.HomeHeader()
        this.SearchEntry()

        if (this.loading) {
          Column() {
            LoadingProgress()
              .width(38)
              .height(38)
              .color(AppColors.primary)
            Text('正在加载首页')
              .fontSize(14)
              .fontColor(AppColors.textSecondary)
              .margin({ top: 12 })
          }
          .width('100%')
          .padding({ top: 90, bottom: 90 })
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
            Text('点击重试')
              .fontSize(14)
              .fontColor('#FFFFFF')
              .backgroundColor(AppColors.primary)
              .padding({ left: 20, right: 20, top: 8, bottom: 8 })
              .borderRadius(18)
              .margin({ top: 16 })
              .onClick(() => {
                this.reload();
              })
          }
          .width('100%')
          .padding({ top: 70, bottom: 70 })
          .justifyContent(FlexAlign.Center)
        } else {
          if (this.newSongs.length > 0 || this.playlists.length > 0) {
            Scroll() {
              Row() {
                if (this.newSongs.length > 0) {
                  Column() {
                    FeatureCard({
                      label: '新歌速递',
                      title: '现在就听',
                      subtitle: this.newSongs[0].name + ' - ' + this.newSongs[0].artist,
                      cover: this.newSongs[0].cover,
                      bgColor: AppColors.blue,
                      icon: $r('app.media.ic_music_note'),
                      onTap: (): void => {
                        this.playAllNew();
                      }
                    })
                  }
                  .margin({ right: 14 })
                }
                if (this.playlists.length > 0) {
                  FeatureCard({
                    label: '宝藏歌单',
                    title: '歌单推荐',
                    subtitle: this.playlists[0].name,
                    cover: this.playlists[0].cover,
                    bgColor: AppColors.green,
                    icon: $r('app.media.ic_queue_music'),
                    onTap: (): void => {
                      this.openFirstPlaylist();
                    }
                  })
                }
              }
              .padding({ left: 20, right: 20 })
            }
            .width('100%')
            .scrollable(ScrollDirection.Horizontal)
            .scrollBar(BarState.Off)
            .edgeEffect(EdgeEffect.Spring)
            .margin({ top: 18 })
          }

          Scroll() {
            Row() {
              this.FilterChip(0, $r('app.media.ic_star'), '精选')
              this.FilterChip(1, $r('app.media.ic_queue_music'), '歌单')
              this.FilterChip(2, $r('app.media.ic_music_note'), '新歌')
              this.FilterChip(3, $r('app.media.ic_local_fire_department'), '热搜')
            }
            .padding({ left: 20, right: 20 })
          }
          .width('100%')
          .scrollable(ScrollDirection.Horizontal)
          .scrollBar(BarState.Off)
          .edgeEffect(EdgeEffect.Spring)
          .margin({ top: 16 })

          if (this.filter === 0) {
            if (this.newSongs.length > 0) {
              SectionHeader({
                title: '新歌速递',
                showPlay: true,
                onPlay: (): void => {
                  this.playAllNew();
                }
              })
              ForEach(this.newSongs.slice(0, FEATURE_ROW_LIMIT), (song: Song, index: number) => {
                SongRow({
                  song: song,
                  favorite: this.isFavorite(song.id),
                  showDivider: index + 1 < Math.min(this.newSongs.length, FEATURE_ROW_LIMIT),
                  onTap: (item: Song): void => {
                    this.playNewSong(item);
                  },
                  onFavorite: (item: Song): void => {
                    this.toggleFavorite(item);
                  }
                })
              }, (song: Song, index: number): string => song.id + '-' + index.toString())
            }
            if (this.playlists.length > 0) {
              SectionHeader({
                title: '宝藏歌单推荐',
                showRefresh: true,
                onRefresh: (): void => {
                  this.refreshPlaylists();
                }
              })
              Scroll() {
                Row() {
                  ForEach(this.playlists, (playlist: Playlist) => {
                    Column() {
                      PlaylistCard({
                        playlist: playlist,
                        cardWidth: 152,
                        onTap: (item: Playlist): void => {
                          this.onOpenPlaylist(item);
                        }
                      })
                    }
                    .margin({ right: 14 })
                  }, (playlist: Playlist): string => playlist.id)
                }
                .padding({ left: 20, right: 6 })
              }
              .width('100%')
              .scrollable(ScrollDirection.Horizontal)
              .scrollBar(BarState.Off)
              .edgeEffect(EdgeEffect.Spring)
              .margin({ top: 2, bottom: 4 })
            }
            if (this.newSongs.length === 0 && this.playlists.length === 0) {
              Column() {
                this.EmptyCard('还没有推荐内容')
              }
              .width('100%')
              .padding({ left: 20, right: 20 })
            }
          } else if (this.filter === 1) {
            SectionHeader({
              title: '推荐歌单',
              showRefresh: true,
              onRefresh: (): void => {
                this.refreshPlaylists();
              }
            })
            if (this.playlists.length > 0) {
              Column() {
                Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.SpaceBetween }) {
                  ForEach(this.playlists, (playlist: Playlist) => {
                    Column() {
                      PlaylistCard({
                        playlist: playlist,
                        fill: true,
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
              }
              .width('100%')
              .padding({ left: 20, right: 20 })
            } else {
              Column() {
                this.EmptyCard('还没有推荐歌单')
              }
              .width('100%')
              .padding({ left: 20, right: 20 })
            }
          } else if (this.filter === 2) {
            SectionHeader({
              title: '新歌速递',
              showPlay: true,
              onPlay: (): void => {
                this.playAllNew();
              }
            })
            if (this.newSongs.length > 0) {
              ForEach(this.newSongs, (song: Song, index: number) => {
                SongRow({
                  song: song,
                  favorite: this.isFavorite(song.id),
                  showDivider: index < this.newSongs.length - 1,
                  onTap: (item: Song): void => {
                    this.playNewSong(item);
                  },
                  onFavorite: (item: Song): void => {
                    this.toggleFavorite(item);
                  }
                })
              }, (song: Song, index: number): string => song.id + '-' + index.toString())
            } else {
              Column() {
                this.EmptyCard('还没有新歌')
              }
              .width('100%')
              .padding({ left: 20, right: 20 })
            }
          } else {
            SectionHeader({ title: '热门搜索' })
            if (this.hot.length > 0) {
              Column() {
                Column() {
                  ForEach(this.hot, (word: string, index: number) => {
                    Row() {
                      Text((index + 1).toString())
                        .fontSize(16)
                        .fontWeight(FontWeight.Bold)
                        .fontColor(index < 3 ? AppColors.primary : AppColors.textMuted)
                        .width(26)
                      Text(word)
                        .fontSize(16)
                        .fontColor(AppColors.text)
                        .layoutWeight(1)
                        .maxLines(1)
                        .textOverflow({ overflow: TextOverflow.Ellipsis })
                      Image($r('app.media.ic_chevron_right'))
                        .width(18)
                        .height(18)
                        .fillColor(AppColors.textMuted)
                    }
                    .width('100%')
                    .padding({ left: 18, right: 14, top: 13, bottom: 13 })
                    .alignItems(VerticalAlign.Center)
                    .onClick(() => {
                      this.onSearch(word);
                    })
                  }, (word: string, index: number): string => index.toString() + word)
                }
                .width('100%')
                .backgroundColor(AppColors.surface)
                .borderRadius(24)
              }
              .width('100%')
              .padding({ left: 20, right: 20 })
            } else {
              Column() {
                this.EmptyCard('暂时没有热搜')
              }
              .width('100%')
              .padding({ left: 20, right: 20 })
            }
          }
        }

        Row()
          .width('100%')
          .height(180)
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Off)
    .edgeEffect(EdgeEffect.Spring)
  }
}

