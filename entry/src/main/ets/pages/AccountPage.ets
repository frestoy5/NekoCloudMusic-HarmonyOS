import { Playlist, Song, UserInfo } from '../model/Models';
import { NeteaseApi } from '../net/NeteaseApi';
import { AppStore } from '../store/AppStore';
import { PlayerController } from '../player/PlayerController';
import { imageUrl } from '../util/Format';
import { promptAction } from '@kit.ArkUI';
import {
  C_BG,
  C_DIVIDER,
  C_CARD,
  C_FILL_SOFT,
  C_ON_ACCENT,
  C_RED,
  C_RED_TINT,
  C_TEXT,
  C_TEXT_SUB,
  C_TEXT_WEAK,
  F_TITLE
} from '../theme/Theme';
import { I_CHEVRON_LEFT, I_HEART, I_PERSON, I_SETTINGS } from '../theme/Icons';
import { CircleIconButton } from '../components/CircleIconButton';
import { IconGlyph } from '../components/IconGlyph';
import { PlaylistCard } from '../components/PlaylistCard';
import { SectionHeader } from '../components/SectionHeader';
import { SongRow } from '../components/SongRow';
import { AppInfo } from '../theme/Theme';
import { QQApi } from '../net/QQApi';
import { KuwoApi } from '../net/KuwoApi';
import { SOURCE_BILIBILI, SOURCE_KUGOU, SOURCE_KUWO, SOURCE_QQ, SOURCE_YOUTUBE } from '../model/Source';

@Component
export struct AccountPage {
  onClose: () => void = () => {};
  onShowCookie: () => void = () => {};
  onOpenWebLogin: (source: string) => void = (source: string) => {};
  onOpenPlaylist: (playlist: Playlist) => void = (playlist: Playlist) => {};
  onOpenSettings: () => void = () => {};
  @StorageLink('cookie') @Watch('onCookieChanged') cookie: string = '';
  @StorageLink('loginRevision') loginRevision: number = 0;
  @StorageLink('favorites') favorites: Song[] = [];
  @StorageLink('nickname') nickname: string = '';
  @StorageLink('avatar') avatar: string = '';
  @State playlists: Playlist[] = [];
  @State loadingUser: boolean = false;
  @State userError: string = '';

  aboutToAppear(): void {
    if (this.cookie.length > 0) {
      this.loadUser();
    }
  }

  onCookieChanged(): void {
    this.loadUser();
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
        this.playlists = await NeteaseApi.userPlaylists(info.userId);
      }
    } catch (err) {
      this.userError = '加载账号信息失败';
    }
    this.loadingUser = false;
  }

  private logout(): void {
    AppStore.setCookie('').then(() => {
      this.playlists = [];
      this.userError = '';
    }).catch((err: Error) => {
      console.error('Failed to clear cookie: ' + err.message);
    });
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

  private playFavorite(song: Song): void {
    const index: number = this.favorites.findIndex((item: Song): boolean => item.id === song.id);
    if (index < 0) {
      return;
    }
    PlayerController.get().setQueue(this.favorites, index);
    AppStorage.setOrCreate<boolean>('showPlayer', true);
  }

  private playAllFavorites(): void {
    if (this.favorites.length === 0) {
      return;
    }
    PlayerController.get().setQueue(this.favorites, 0);
    AppStorage.setOrCreate<boolean>('showPlayer', true);
  }

  @Builder
  SectionLabel(text: string) {
    Text(text)
      .fontSize(14)
      .fontColor(C_TEXT_SUB)
      .width('100%')
      .margin({ left: 12, top: 20, bottom: 8 })
  }

  @Builder
  ProfileCard() {
    Column() {
      Row() {
        if (this.avatar.length > 0) {
          Image(imageUrl(this.avatar, 200))
            .width(56)
            .height(56)
            .borderRadius(28)
            .objectFit(ImageFit.Cover)
            .backgroundColor(C_FILL_SOFT)
        } else {
          Row() {
            IconGlyph({ symbol: I_PERSON, iconSize: 28, color: C_RED })
          }
          .width(56)
          .height(56)
          .borderRadius(28)
          .backgroundColor(C_RED_TINT)
          .justifyContent(FlexAlign.Center)
        }
        Column({ space: 4 }) {
          Text(this.nickname.length > 0 ? this.nickname : (this.cookie.length > 0 ? '已导入 Cookie' : '未登录'))
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor(C_TEXT)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
          Text(this.cookie.length > 0 ? '网易云账号' : '导入 Cookie 可同步账号歌单')
            .fontSize(12.5)
            .fontColor(C_TEXT_SUB)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }
        .layoutWeight(1)
        .margin({ left: 13 })
        .alignItems(HorizontalAlign.Start)
        Button(this.cookie.length > 0 ? '更换' : '导入')
          .height(34)
          .fontSize(13)
          .fontColor(C_ON_ACCENT)
          .backgroundColor(C_RED)
          .borderRadius(17)
          .padding({ left: 15, right: 15 })
          .onClick(() => {
            this.onShowCookie();
          })
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)

      if (this.cookie.length > 0) {
        Divider()
          .strokeWidth(0.6)
          .color(C_FILL_SOFT)
          .margin({ top: 14, bottom: 8 })
        Row() {
          if (this.loadingUser) {
            LoadingProgress()
              .width(14)
              .height(14)
              .color(C_RED)
            Text('正在读取账号信息')
              .fontSize(12)
              .fontColor(C_TEXT_SUB)
              .margin({ left: 8 })
          } else if (this.userError.length > 0) {
            Text(this.userError)
              .fontSize(12)
              .fontColor(C_RED)
              .maxLines(2)
          } else {
            Row()
              .width(7)
              .height(7)
              .borderRadius(4)
              .backgroundColor(C_RED)
            Text('已登录')
              .fontSize(12)
              .fontColor(C_TEXT_SUB)
              .margin({ left: 6 })
          }
          Blank()
          Text('退出登录')
            .fontSize(12)
            .fontColor(C_TEXT_WEAK)
            .padding({ top: 6, bottom: 6, left: 8 })
            .onClick(() => {
              this.logout();
            })
        }
        .width('100%')
        .alignItems(VerticalAlign.Center)
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor(C_CARD)
    .borderRadius(16)
  }

  private isSourceLoggedIn(source: string): boolean {
    if (source === SOURCE_BILIBILI || source === SOURCE_YOUTUBE || source === SOURCE_KUGOU) {
      return AppStore.getSourceCookie(source).length > 0;
    }
    if (source === SOURCE_QQ) {
      return QQApi.isLoggedIn();
    }
    if (source === SOURCE_KUWO) {
      return KuwoApi.isLoggedIn();
    }
    return false;
  }

  @Builder
  SourceLoginRow(source: string, label: string) {
    Row({ space: 10 }) {
      Column({ space: 3 }) {
        Text(label)
          .fontSize(15)
          .fontColor(C_TEXT)
        Text(this.isSourceLoggedIn(source) ? '已登录' : '未登录')
          .fontSize(11.5)
          .fontColor(this.isSourceLoggedIn(source) ? C_RED : C_TEXT_WEAK)
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      Button(this.isSourceLoggedIn(source) ? '退出登录' : '登录')
        .height(30)
        .fontSize(12)
        .fontColor(this.isSourceLoggedIn(source) ? C_TEXT_SUB : C_ON_ACCENT)
        .backgroundColor(this.isSourceLoggedIn(source) ? C_FILL_SOFT : C_RED)
        .borderRadius(15)
        .padding({ left: 12, right: 12 })
        .onClick(() => {
          if (!this.isSourceLoggedIn(source)) {
            this.onOpenWebLogin(source);
            return;
          }
          AppStore.setSourceCookie(source, '').then(() => {
            AppStorage.setOrCreate<number>('loginRevision', Date.now());
            promptAction.showToast({ message: label + ' 已退出登录' });
          }).catch((err: Error) => {
            console.error('Failed to clear source cookie: ' + err.message);
          });
        })
    }
    .width('100%')
    .height(56)
    .padding({ left: 14, right: 10 })
    .alignItems(VerticalAlign.Center)
  }

  @Builder
  OtherSources() {
    Column() {
      Column() {
        this.SourceLoginRow(SOURCE_QQ, 'QQ 音乐')
        Divider().strokeWidth(0.6).color(C_DIVIDER).margin({ left: 14, right: 14 })
        this.SourceLoginRow(SOURCE_KUWO, '酷我音乐')
        Divider().strokeWidth(0.6).color(C_DIVIDER).margin({ left: 14, right: 14 })
        this.SourceLoginRow(SOURCE_KUGOU, '酷狗音乐')
        Divider().strokeWidth(0.6).color(C_DIVIDER).margin({ left: 14, right: 14 })
        this.SourceLoginRow(SOURCE_BILIBILI, '哔哩哔哩')
        Divider().strokeWidth(0.6).color(C_DIVIDER).margin({ left: 14, right: 14 })
        this.SourceLoginRow(SOURCE_YOUTUBE, 'YouTube')
      }
      .width('100%')
      .backgroundColor(C_CARD)
      .borderRadius(16)
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 10 })
  }

  build() {
    Column() {
      Row() {
        CircleIconButton({
          icon: I_CHEVRON_LEFT,
          iconSize: 22,
          buttonSize: 40,
          bgColor: C_FILL_SOFT,
          edgeColor: '#00000000',
          onTap: () => {
            this.onClose();
          }
        })
        Text('账号中心')
          .fontSize(F_TITLE)
          .fontWeight(FontWeight.Bold)
          .fontColor(C_TEXT)
          .margin({ left: 10 })
          .layoutWeight(1)
        CircleIconButton({
          icon: I_SETTINGS,
          iconSize: 20,
          buttonSize: 40,
          onTap: () => {
            this.onOpenSettings();
          }
        })
      }
      .width('100%')
      .height(60)
      .padding({ left: 16, right: 16 })
      .alignItems(VerticalAlign.Center)

      Scroll() {
        Column() {
          Column() {
            this.ProfileCard()
          }
          .width('100%')
          .padding({ left: 16, right: 16 })
          .margin({ top: 4 })

          this.SectionLabel('其他数据源')
          this.OtherSources()

          if (this.cookie.length > 0) {
            SectionHeader({ title: '我的歌单' })
            if (this.loadingUser) {
              Row({ space: 10 }) {
                LoadingProgress()
                  .width(18)
                  .height(18)
                  .color(C_RED)
                Text('正在读取账号歌单')
                  .fontSize(13)
                  .fontColor(C_TEXT_SUB)
              }
              .width('100%')
              .padding({ left: 16, top: 6, bottom: 6 })
            } else if (this.playlists.length > 0) {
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
              .width('100%')
              .scrollable(ScrollDirection.Horizontal)
              .scrollBar(BarState.Off)
              .edgeEffect(EdgeEffect.Spring)
            }
          }

          SectionHeader({
            title: '我喜欢的音乐',
            showPlay: this.favorites.length > 0,
            onPlay: (): void => {
              this.playAllFavorites();
            }
          })

          if (this.favorites.length === 0) {
            Column({ space: 8 }) {
              IconGlyph({ symbol: I_HEART, iconSize: 34, color: C_TEXT_WEAK })
              Text('还没有收藏的歌曲')
                .fontSize(14)
                .fontColor(C_TEXT)
              Text('点歌曲右侧的爱心，收藏会保存在本机')
                .fontSize(12)
                .fontColor(C_TEXT_SUB)
            }
            .width('100%')
            .padding({ top: 26, bottom: 26 })
            .alignItems(HorizontalAlign.Center)
          } else {
            ForEach(this.favorites, (song: Song, index: number) => {
              SongRow({
                song: song,
                favorite: this.isFavorite(song.id),
                showDivider: index < this.favorites.length - 1,
                onTap: (item: Song): void => {
                  this.playFavorite(item);
                },
                onFavorite: (item: Song): void => {
                  this.toggleFavorite(item);
                }
              })
            }, (song: Song, index: number): string => song.id + '-' + index.toString())
          }

          Text('NekoMusicA · HarmonyOS ' + AppInfo.version)
            .fontSize(12)
            .fontColor(C_TEXT_WEAK)
            .width('100%')
            .textAlign(TextAlign.Center)
            .margin({ top: 24, bottom: 38 })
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
    .backgroundColor(C_BG)
  }
}
