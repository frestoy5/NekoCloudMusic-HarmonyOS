import { Playlist, Song, UserInfo } from '../model/Models';
import { NeteaseApi } from '../net/NeteaseApi';
import { QQApi } from '../net/QQApi';
import { KuwoApi } from '../net/KuwoApi';
import { SOURCE_KUWO, SOURCE_NETEASE, SOURCE_QQ, sourceLabel } from '../model/Source';
import { AppStore } from '../store/AppStore';
import { SelectSession } from '../store/Selection';
import { PlayerController } from '../player/PlayerController';
import { imageUrl } from '../util/Format';
import { promptAction } from '@kit.ArkUI';
import {
  C_CARD,
  C_FILL_SOFT,
  C_ON_ACCENT,
  C_RED,
  C_RED_TINT,
  C_SEG_BG,
  C_SEG_UNSELECTED,
  C_TEXT,
  C_TEXT_SUB,
  C_TEXT_WEAK
} from '../theme/Theme';
import { I_ERROR, I_HEART, I_HISTORY, I_PERSON, I_PLAY } from '../theme/Icons';
import { IconGlyph } from './IconGlyph';
import { PlaylistCard } from './PlaylistCard';
import { SongRow } from './SongRow';
import { SearchTopBar } from './SearchTopBar';
import { tabAppear } from '../theme/Motion';
import { curves } from '@kit.ArkUI';

interface LibraryTabDef {
  id: string;
  label: string;
}

const LIBRARY_TABS: LibraryTabDef[] = [
  { id: 'recent', label: '最近' },
  { id: 'favorites', label: '本地收藏' },
  { id: SOURCE_NETEASE, label: '网易云' },
  { id: SOURCE_QQ, label: 'QQ 音乐' },
  { id: SOURCE_KUWO, label: '酷我' }
];

/** 历史页（Android 版的 Library）：最近播放 / 收藏 / 网易云来源。 */
@Component
export struct HistoryTab {
  @StorageLink('cookie') @Watch('onCookieChanged') cookie: string = '';
  @StorageLink('favorites') favorites: Song[] = [];
  @StorageLink('recentSongs') recentSongs: Song[] = [];
  @StorageLink('selectActive') selectActive: boolean = false;
  @StorageLink('selectCount') selectCount: number = 0;
  @StorageLink('nickname') nickname: string = '';
  @StorageLink('avatar') avatar: string = '';
  @State tab: string = 'recent';
  @State playlists: Playlist[] = [];
  @State loadingUser: boolean = false;
  @State userError: string = '';
  @State loadedSource: string = '';
  onOpenPlaylist: (playlist: Playlist) => void = (playlist: Playlist) => {};
  onShowCookie: () => void = () => {};
  onOpenWebLogin: (source: string) => void = (source: string) => {};
  onSearch: (keyword: string) => void = (keyword: string) => {};

  aboutToAppear(): void {
    if (this.cookie.length > 0) {
      this.loadUser();
    }
  }

  onCookieChanged(): void {
    if (this.tab === SOURCE_NETEASE) {
      this.loadUser();
    }
  }

  private switchTab(id: string): void {
    animateTo({ duration: 220, curve: curves.springMotion(0.35, 0.9) }, () => {
      this.tab = id;
      if (id === SOURCE_NETEASE || id === SOURCE_QQ || id === SOURCE_KUWO) {
        this.loadSource(id);
      }
    });
  }

  /** 加载某个数据源的账号歌单。 */
  private async loadSource(source: string): Promise<void> {
    this.loadedSource = source;
    this.playlists = [];
    this.userError = '';
    this.loadingUser = false;
    if (source === SOURCE_NETEASE) {
      return this.loadUser();
    }
    if (source === SOURCE_QQ) {
      if (!QQApi.isLoggedIn()) {
        return;
      }
      this.loadingUser = true;
      try {
        this.playlists = await QQApi.userPlaylists();
      } catch (err) {
        this.userError = '加载 QQ 音乐歌单失败';
      }
      this.loadingUser = false;
      return;
    }
    if (source === SOURCE_KUWO) {
      if (!KuwoApi.isLoggedIn()) {
        return;
      }
      this.loadingUser = true;
      try {
        this.playlists = await KuwoApi.userPlaylists();
      } catch (err) {
        this.userError = '加载酷我音乐歌单失败';
      }
      this.loadingUser = false;
    }
  }

  private sourceLoggedIn(source: string): boolean {
    if (source === SOURCE_NETEASE) {
      return this.cookie.length > 0;
    }
    if (source === SOURCE_QQ) {
      return QQApi.isLoggedIn();
    }
    if (source === SOURCE_KUWO) {
      return KuwoApi.isLoggedIn();
    }
    return false;
  }

  private async loadUser(): Promise<void> {
    if (this.cookie.length === 0) {
      this.playlists = [];
      this.loadingUser = false;
      this.userError = '';
      return;
    }
    this.loadingUser = true;
    this.userError = '';
    try {
      const info: UserInfo | null = await NeteaseApi.userInfo();
      if (info === null) {
        this.userError = 'Cookie 无效或已过期，请重新导入';
        this.playlists = [];
      } else {
        AppStorage.setOrCreate<string>('nickname', info.nickname);
        AppStorage.setOrCreate<string>('avatar', info.avatar);
        const lists: Playlist[] = await NeteaseApi.userPlaylists(info.userId);
        this.playlists = lists;
      }
    } catch (err) {
      this.userError = '加载账号信息失败';
      this.playlists = [];
    }
    this.loadingUser = false;
  }

  private isFavorite(songId: string): boolean {
    return this.favorites.some((song: Song): boolean => song.id === songId);
  }

  private enterSelection(): void {
    SelectSession.enter(
      this.recentSongs.slice(0, 1),
      [
        { id: 'play', label: '播放', primary: false },
        { id: 'favorite', label: '收藏', primary: false },
        { id: 'delete', label: '删除记录', primary: true }
      ],
      (song: Song): void => {
        SelectSession.toggle(song);
      },
      (actionId: string, songs: Song[]): void => {
        if (actionId === 'play' && songs.length > 0) {
          this.playList(songs, 0);
        } else if (actionId === 'favorite') {
          for (let i = 0; i < songs.length; i++) {
            AppStore.toggleFavorite(songs[i]);
          }
          promptAction.showToast({ message: '已收藏 ' + songs.length.toString() + ' 首' });
        } else if (actionId === 'delete') {
          promptAction.showToast({ message: '批量删除记录待接入' });
        }
      },
      (): void => {
      }
    );
  }

  private handleSongTap(song: Song, index: number, pool: Song[]): void {
    if (SelectSession.isActive()) {
      SelectSession.toggle(song);
      return;
    }
    this.playList(pool, index);
  }

  private handleSongLongPress(song: Song): void {
    if (SelectSession.isActive()) {
      SelectSession.toggle(song);
      return;
    }
    this.enterSelection();
    SelectSession.toggle(song);
  }

  private toggleFavorite(song: Song): void {
    AppStore.toggleFavorite(song).then((added: boolean) => {
      promptAction.showToast({ message: added ? '已收藏' : '已取消收藏' });
    }).catch((err: Error) => {
      console.error('Failed to toggle favorite: ' + err.message);
    });
  }

  private playList(songs: Song[], index: number): void {
    if (songs.length === 0) {
      return;
    }
    PlayerController.get().setQueue(songs, index);
    AppStorage.setOrCreate<boolean>('showPlayer', true);
  }

  @Builder
  PlayAllRow(count: number, songs: Song[]) {
    Row() {
      Text('共 ' + count.toString() + ' 首')
        .fontSize(13)
        .fontColor(C_TEXT_SUB)
      Blank()
      Row() {
        IconGlyph({ symbol: I_PLAY, iconSize: 14, color: C_ON_ACCENT })
      }
      .width(30)
      .height(30)
      .borderRadius(15)
      .backgroundColor(C_RED)
      .justifyContent(FlexAlign.Center)
      .alignItems(VerticalAlign.Center)
      .onClick(() => {
        this.playList(songs, 0);
      })
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 10, bottom: 4 })
    .alignItems(VerticalAlign.Center)
  }

  @Builder
  EmptyBox(symbol: Resource, title: string, subtitle: string) {
    Column({ space: 10 }) {
      IconGlyph({ symbol: symbol, iconSize: 38, color: C_TEXT_WEAK })
      Text(title)
        .fontSize(15)
        .fontColor(C_TEXT)
      Text(subtitle)
        .fontSize(12)
        .fontColor(C_TEXT_SUB)
        .textAlign(TextAlign.Center)
        .width('80%')
    }
    .width('100%')
    .padding({ top: 46, bottom: 46 })
    .alignItems(HorizontalAlign.Center)
  }

  @Builder
  SourceTab(source: string) {
    if (!this.sourceLoggedIn(source)) {
      Column({ space: 12 }) {
        IconGlyph({ symbol: I_PERSON, iconSize: 40, color: C_TEXT_WEAK })
        Text('登录' + sourceLabel(source))
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor(C_TEXT)
        Text('登录后可以查看账号歌单')
          .fontSize(12)
          .fontColor(C_TEXT_SUB)
        Button('登录')
          .height(38)
          .fontSize(14)
          .fontColor(C_ON_ACCENT)
          .backgroundColor(C_RED)
          .borderRadius(19)
          .padding({ left: 21, right: 21 })
          .margin({ top: 4 })
          .onClick(() => {
            if (source === SOURCE_NETEASE) {
              this.onShowCookie();
            } else {
              this.onOpenWebLogin(source);
            }
          })
      }
      .width('100%')
      .padding({ top: 46, bottom: 46 })
      .alignItems(HorizontalAlign.Center)
    } else if (this.loadingUser) {
      Column({ space: 10 }) {
        LoadingProgress()
          .width(28)
          .height(28)
          .color(C_RED)
        Text('正在读取账号歌单')
          .fontSize(13)
          .fontColor(C_TEXT_SUB)
      }
      .width('100%')
      .padding({ top: 46, bottom: 46 })
      .alignItems(HorizontalAlign.Center)
    } else if (this.userError.length > 0) {
      Column({ space: 12 }) {
        IconGlyph({ symbol: I_ERROR, iconSize: 36, color: C_TEXT_WEAK })
        Text(this.userError)
          .fontSize(14)
          .fontColor(C_TEXT_SUB)
          .textAlign(TextAlign.Center)
        Button('重新加载')
          .height(38)
          .fontSize(14)
          .fontColor(C_ON_ACCENT)
          .backgroundColor(C_RED)
          .borderRadius(19)
          .padding({ left: 21, right: 21 })
          .onClick(() => {
            this.loadSource(source);
          })
      }
      .width('100%')
      .padding({ top: 46, bottom: 46 })
      .alignItems(HorizontalAlign.Center)
    } else if (this.playlists.length === 0) {
      this.EmptyBox(I_PERSON, '还没有账号歌单', '在 ' + sourceLabel(source) + ' 里创建或收藏一张歌单，这里就会显示出来')
    } else {
      Column() {
        if (source === SOURCE_NETEASE) {
          Row({ space: 10 }) {
            if (this.avatar.length > 0) {
              Image(imageUrl(this.avatar, 120))
                .width(32)
                .height(32)
                .borderRadius(16)
                .objectFit(ImageFit.Cover)
                .backgroundColor(C_FILL_SOFT)
            } else {
              Row() {
                IconGlyph({ symbol: I_PERSON, iconSize: 18, color: C_RED })
              }
              .width(32)
              .height(32)
              .borderRadius(16)
              .backgroundColor(C_RED_TINT)
              .justifyContent(FlexAlign.Center)
            }
            Text(this.nickname.length > 0 ? this.nickname : '网易云账号')
              .fontSize(15)
              .fontWeight(FontWeight.Medium)
              .fontColor(C_TEXT)
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .layoutWeight(1)
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 12, bottom: 8 })
          .alignItems(VerticalAlign.Center)
        }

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
        .padding({ left: 16, right: 16 })
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
    }
  }

  build() {
    Column() {
      SearchTopBar({
        onOpenSearch: (): void => {
          this.onSearch('');
        },
        onRefresh: (): void => {
          this.loadUser();
        }
      })
      Scroll() {
      Column() {
        Column() {
          Scroll() {
            Row({ space: 6 }) {
              ForEach(LIBRARY_TABS, (item: LibraryTabDef) => {
                Text(item.label)
                  .fontSize(13)
                  .fontWeight(this.tab === item.id ? FontWeight.Medium : FontWeight.Normal)
                  .fontColor(this.tab === item.id ? C_ON_ACCENT : C_SEG_UNSELECTED)
                  .padding({ left: 14, right: 14, top: 8, bottom: 8 })
                  .backgroundColor(this.tab === item.id ? C_RED : C_SEG_BG)
                  .borderRadius(17)
                  .onClick(() => {
                    this.switchTab(item.id);
                  })
              }, (item: LibraryTabDef): string => item.id)
            }
            .padding({ left: 16, right: 16 })
          }
          .width('100%')
          .scrollable(ScrollDirection.Horizontal)
          .scrollBar(BarState.Off)
          .padding({ top: 4, bottom: 4 })
        }
        .width('100%')

        Column() {
        if (this.tab === 'recent') {
          if (this.recentSongs.length === 0) {
            this.EmptyBox(I_HISTORY, '还没有播放记录', '播放过的歌曲会出现在这里')
          } else {
            this.PlayAllRow(this.recentSongs.length, this.recentSongs)
            ForEach(this.recentSongs, (song: Song, index: number) => {
              SongRow({
                song: song,
                favorite: this.isFavorite(song.id),
                showDivider: index < this.recentSongs.length - 1,
                onTap: (item: Song): void => {
                  this.handleSongTap(item, index, this.recentSongs);
                },
                onFavorite: (item: Song): void => {
                  this.toggleFavorite(item);
                },
                onLongPress: (): void => {
                  this.handleSongLongPress(song);
                }
              })
            }, (song: Song, index: number): string => song.id + '-' + index.toString())
          }
        } else if (this.tab === 'favorites') {
          if (this.favorites.length === 0) {
            this.EmptyBox(I_HEART, '还没有收藏的歌曲', '点歌曲右侧的爱心，收藏会保存在本机')
          } else {
            this.PlayAllRow(this.favorites.length, this.favorites)
            ForEach(this.favorites, (song: Song, index: number) => {
              SongRow({
                song: song,
                favorite: this.isFavorite(song.id),
                showDivider: index < this.favorites.length - 1,
                onTap: (item: Song): void => {
                  this.playList(this.favorites, index);
                },
                onFavorite: (item: Song): void => {
                  this.toggleFavorite(item);
                }
              })
            }, (song: Song, index: number): string => song.id + '-' + index.toString())
          }
        } else {
          this.SourceTab(this.tab)
        }
        }
        .width('100%')
        .transition(tabAppear())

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
  .width('100%')
  .height('100%')
}
}
