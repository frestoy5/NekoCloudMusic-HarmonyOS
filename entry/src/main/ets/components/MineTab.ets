import { Playlist, Song, UserInfo } from '../model/Models';
import { NeteaseApi } from '../net/NeteaseApi';
import { AppStore } from '../store/AppStore';
import { PlayerController } from '../player/PlayerController';
import { imageUrl } from '../util/Format';
import { promptAction } from '@kit.ArkUI';
import { AppColors, AppInfo } from '../theme/Theme';
import { CircleIconButton } from './CircleIconButton';
import { PlaylistCard } from './PlaylistCard';
import { SectionHeader } from './SectionHeader';
import { SongRow } from './SongRow';

@Component
export struct MineTab {
  @StorageLink('cookie') @Watch('onCookieChanged') cookie: string = '';
  @StorageLink('favorites') favorites: Song[] = [];
  @StorageLink('nickname') nickname: string = '';
  @StorageLink('avatar') avatar: string = '';
  @State playlists: Playlist[] = [];
  @State loadingUser: boolean = false;
  @State userError: string = '';
  onShowCookie: () => void = () => {};
  onOpenPlaylist: (playlist: Playlist) => void = (playlist: Playlist) => {};
  onOpenSettings: () => void = () => {};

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
        const lists: Playlist[] = await NeteaseApi.userPlaylists(info.userId);
        this.playlists = lists;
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
  Profile() {
    Row() {
      Row() {
        if (this.avatar.length > 0) {
          Image(imageUrl(this.avatar, 200))
            .width(64)
            .height(64)
            .borderRadius(32)
            .objectFit(ImageFit.Cover)
            .backgroundColor(AppColors.surfaceAlt)
            .border({ width: 2, color: '#FFFFFF' })
        } else {
          Row() {
            Image($r('app.media.ic_person'))
              .width(30)
              .height(30)
              .fillColor(AppColors.primary)
          }
          .width(64)
          .height(64)
          .borderRadius(32)
          .backgroundColor(AppColors.primarySoft)
          .justifyContent(FlexAlign.Center)
          .alignItems(VerticalAlign.Center)
        }
        Column() {
          Text(this.nickname.length > 0 ? this.nickname : (this.cookie.length > 0 ? '已导入 Cookie' : '未登录'))
            .fontSize(19)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.text)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
          Text(this.cookie.length > 0 ? '网易云账号' : '导入 Cookie 可同步账号歌单')
            .fontSize(13)
            .fontColor(AppColors.textSecondary)
            .margin({ top: 4 })
        }
        .layoutWeight(1)
        .margin({ left: 14 })
        .alignItems(HorizontalAlign.Start)

        Button(this.cookie.length > 0 ? '更换' : '导入')
          .height(36)
          .fontSize(14)
          .fontColor('#FFFFFF')
          .backgroundColor(AppColors.primary)
          .borderRadius(18)
          .padding({ left: 16, right: 16 })
          .onClick(() => {
            this.onShowCookie();
          })
      }
      .width('100%')
      .padding(18)
      .backgroundColor(AppColors.surface)
      .borderRadius(28)
      .shadow({ radius: 18, color: '#12000000', offsetX: 0, offsetY: 5 })
      .alignItems(VerticalAlign.Center)
    }
    .width('100%')
    .padding({ left: 20, right: 20 })
    .margin({ top: 16 })
  }

  @Builder
  ProfileStatus() {
    Row() {
      if (this.loadingUser) {
        LoadingProgress()
          .width(16)
          .height(16)
          .color(AppColors.primary)
        Text('正在读取账号信息')
          .fontSize(12)
          .fontColor(AppColors.textSecondary)
          .margin({ left: 8 })
      } else if (this.userError.length > 0) {
        Text(this.userError)
          .fontSize(12)
          .fontColor(AppColors.danger)
      } else {
        Row()
          .width(8)
          .height(8)
          .borderRadius(4)
          .backgroundColor('#2FA36B')
        Text('已登录')
          .fontSize(12)
          .fontColor(AppColors.textSecondary)
          .margin({ left: 6 })
      }
      Blank()
      Text('退出登录')
        .fontSize(12)
        .fontColor(AppColors.textMuted)
        .padding(6)
        .onClick(() => {
          this.logout();
        })
    }
    .width('100%')
    .padding({ left: 26, right: 20, top: 10 })
    .alignItems(VerticalAlign.Center)
  }

  build() {
    Scroll() {
      Column() {
        Row() {
          Text('我的')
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
        }
        .width('100%')
        .padding({ left: 20, right: 16, top: 18 })
        .alignItems(VerticalAlign.Center)

        this.Profile()

        if (this.cookie.length > 0) {
          this.ProfileStatus()
        }

        if (this.cookie.length > 0) {
          SectionHeader({ title: '我的歌单' })
          if (this.loadingUser) {
            Row() {
              LoadingProgress()
                .width(20)
                .height(20)
                .color(AppColors.primary)
              Text('正在读取账号歌单')
                .fontSize(13)
                .fontColor(AppColors.textSecondary)
                .margin({ left: 10 })
            }
            .width('100%')
            .padding({ left: 24, top: 6, bottom: 6 })
          } else if (this.playlists.length > 0) {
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
                }, (playlist: Playlist, index: number): string => playlist.id + '-' + index.toString())
              }
              .padding({ left: 20, right: 6 })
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
          Column() {
            Column() {
              Image($r('app.media.ic_favorite_border'))
                .width(38)
                .height(38)
                .fillColor(AppColors.textMuted)
              Text('还没有收藏的歌曲')
                .fontSize(15)
                .fontColor(AppColors.text)
                .margin({ top: 12 })
              Text('点歌曲右侧的爱心，收藏会保存在本机')
                .fontSize(12)
                .fontColor(AppColors.textSecondary)
                .margin({ top: 6 })
            }
            .width('100%')
            .padding({ top: 30, bottom: 30 })
            .backgroundColor(AppColors.surface)
            .borderRadius(24)
          }
          .width('100%')
          .padding({ left: 20, right: 20 })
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

        Text('YuefanBox HarmonyOS · ' + AppInfo.version)
          .fontSize(12)
          .fontColor(AppColors.textMuted)
          .width('100%')
          .textAlign(TextAlign.Center)
          .margin({ top: 28 })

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

