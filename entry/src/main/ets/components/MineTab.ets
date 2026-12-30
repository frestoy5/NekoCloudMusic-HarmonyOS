import { Playlist, Song, UserInfo } from '../model/Models';
import { NeteaseApi } from '../net/NeteaseApi';
import { AppStore } from '../store/AppStore';
import { PlayerController } from '../player/PlayerController';
import { imageUrl } from '../util/Format';
import { promptAction } from '@kit.ArkUI';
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
        AppStorage.setOrCreate<string>('userId', info.userId);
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

  build() {
    Scroll() {
      Column() {
        Text('我的')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor('#2B2226')
          .width('100%')
          .margin({ top: 14, bottom: 14 })

        Row() {
          if (this.avatar.length > 0) {
            Image(imageUrl(this.avatar, 200))
              .width(64)
              .height(64)
              .borderRadius(32)
              .objectFit(ImageFit.Cover)
              .backgroundColor('#F4E7ED')
          } else {
            Stack() {
              Circle()
                .width(64)
                .height(64)
                .fill('#FFEAF1')
              Text('♪')
                .fontSize(28)
                .fontColor('#E4557A')
            }
          }
          Column() {
            Text(this.nickname.length > 0 ? this.nickname : (this.cookie.length > 0 ? '已导入 Cookie' : '未登录'))
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor('#2B2226')
            Text(this.cookie.length > 0 ? '网易云账号' : '导入 Cookie 后可查看账号歌单')
              .fontSize(12)
              .fontColor('#9A8C91')
              .margin({ top: 4 })
          }
          .layoutWeight(1)
          .margin({ left: 14 })
          .alignItems(HorizontalAlign.Start)

          Text(this.cookie.length > 0 ? '更换' : '导入')
            .fontSize(13)
            .fontColor('#E4557A')
            .padding({ left: 14, right: 14, top: 7, bottom: 7 })
            .backgroundColor('#FFEAF1')
            .borderRadius(16)
            .onClick(() => {
              this.onShowCookie();
            })
        }
        .width('100%')
        .padding(16)
        .backgroundColor('#FFFFFF')
        .borderRadius(20)
        .alignItems(VerticalAlign.Center)

        if (this.cookie.length > 0) {
          Row() {
            if (this.loadingUser) {
              LoadingProgress()
                .width(18)
                .height(18)
                .color('#E4557A')
              Text('正在读取账号信息')
                .fontSize(12)
                .fontColor('#B5A6AC')
                .margin({ left: 8 })
            } else if (this.userError.length > 0) {
              Text(this.userError)
                .fontSize(12)
                .fontColor('#D9534F')
            } else {
              Text('已登录')
                .fontSize(12)
                .fontColor('#8DB38A')
            }
            Blank()
            Text('退出登录')
              .fontSize(12)
              .fontColor('#B5A6AC')
              .padding(6)
              .onClick(() => {
                this.logout();
              })
          }
          .width('100%')
          .padding({ left: 8, right: 4, top: 8 })
        }

        if (this.playlists.length > 0) {
          Text('我的歌单')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor('#2B2226')
            .width('100%')
            .margin({ top: 22, bottom: 10 })

          Column() {
            ForEach(this.playlists, (playlist: Playlist, index: number) => {
              Row() {
                Image(imageUrl(playlist.cover, 120))
                  .width(48)
                  .height(48)
                  .borderRadius(10)
                  .objectFit(ImageFit.Cover)
                  .backgroundColor('#F4E7ED')
                Column() {
                  Text(playlist.name)
                    .fontSize(14)
                    .fontColor('#2B2226')
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                  Text((playlist.special ? '我喜欢的音乐 · ' : '') + playlist.songCount.toString() + ' 首')
                    .fontSize(11)
                    .fontColor('#B5A6AC')
                    .margin({ top: 4 })
                }
                .layoutWeight(1)
                .margin({ left: 12 })
                .alignItems(HorizontalAlign.Start)
                Text('›')
                  .fontSize(22)
                  .fontColor('#CDBFC5')
              }
              .width('100%')
              .padding({ left: 12, right: 12, top: 8, bottom: 8 })
              .alignItems(VerticalAlign.Center)
              .onClick(() => {
                this.onOpenPlaylist(playlist);
              })
            }, (playlist: Playlist, index: number): string => playlist.id + '-' + index.toString())
          }
          .width('100%')
          .backgroundColor('#FFFFFF')
          .borderRadius(16)
        }

        Text('我喜欢的音乐（本机）')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor('#2B2226')
          .width('100%')
          .margin({ top: 22, bottom: 10 })

        if (this.favorites.length === 0) {
          Text('还没有收藏歌曲，点歌曲右侧的 ♡ 即可收藏')
            .fontSize(13)
            .fontColor('#B5A6AC')
            .width('100%')
            .padding(16)
            .backgroundColor('#FFFFFF')
            .borderRadius(16)
        } else {
          Column() {
            ForEach(this.favorites, (song: Song, index: number) => {
              SongRow({
                song: song,
                index: index,
                showIndex: false,
                favorite: this.isFavorite(song.id),
                onTap: (item: Song): void => {
                  this.playFavorite(item);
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

        Text('YuefanBox HarmonyOS · 基于 NekoCloudMusic 改写')
          .fontSize(11)
          .fontColor('#C3B4BA')
          .width('100%')
          .textAlign(TextAlign.Center)
          .margin({ top: 28, bottom: 10 })
      }
      .width('100%')
      .padding({ left: 16, right: 16 })
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Off)
    .edgeEffect(EdgeEffect.Spring)
  }
}

