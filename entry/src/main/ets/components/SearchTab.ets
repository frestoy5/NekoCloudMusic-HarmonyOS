import { Song } from '../model/Models';
import { NeteaseApi } from '../net/NeteaseApi';
import { AppStore } from '../store/AppStore';
import { PlayerController } from '../player/PlayerController';
import { promptAction } from '@kit.ArkUI';
import { SongRow } from './SongRow';

@Component
export struct SearchTab {
  @State keyword: string = '';
  @State results: Song[] = [];
  @State hot: string[] = [];
  @State loading: boolean = false;
  @State searched: boolean = false;
  @State error: string = '';
  @State page: number = 1;
  @State total: number = 0;
  @State hasMore: boolean = false;
  @StorageLink('favorites') favorites: Song[] = [];
  private searchToken: number = 0;

  aboutToAppear(): void {
    this.loadHotSearch();
  }

  private async loadHotSearch(): Promise<void> {
    try {
      this.hot = await NeteaseApi.hotSearch();
    } catch (err) {
      this.hot = [];
    }
  }

  private startSearch(): void {
    const keyword: string = this.keyword.trim();
    if (keyword.length === 0) {
      promptAction.showToast({ message: '请输入搜索内容' });
      return;
    }
    this.searchPage(true);
  }

  private async searchPage(reset: boolean): Promise<void> {
    this.searchToken += 1;
    const token: number = this.searchToken;
    const page: number = reset ? 1 : this.page + 1;
    const keyword: string = this.keyword.trim();
    this.loading = true;
    this.error = '';
    if (reset) {
      this.results = [];
      this.total = 0;
      this.hasMore = false;
    }
    try {
      const result = await NeteaseApi.searchSongs(keyword, page, 30);
      if (token !== this.searchToken) {
        return;
      }
      this.results = reset ? result.songs : this.results.concat(result.songs);
      this.page = page;
      this.total = result.total;
      this.hasMore = result.hasMore;
      this.searched = true;
    } catch (err) {
      if (token === this.searchToken) {
        this.error = '搜索失败，请检查网络后重试';
        this.searched = true;
      }
    }
    if (token === this.searchToken) {
      this.loading = false;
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

  private playSong(song: Song): void {
    const index: number = this.results.findIndex((item: Song): boolean => item.id === song.id);
    if (index < 0) {
      return;
    }
    PlayerController.get().setQueue(this.results, index);
    AppStorage.setOrCreate<boolean>('showPlayer', true);
  }

  build() {
    Column() {
      Row() {
        TextInput({ placeholder: '搜索歌曲、歌手', text: this.keyword })
          .layoutWeight(1)
          .height(42)
          .fontSize(14)
          .fontColor('#2B2226')
          .placeholderColor('#B5A6AC')
          .backgroundColor('#FFFFFF')
          .borderRadius(21)
          .padding({ left: 16, right: 16 })
          .enterKeyType(EnterKeyType.Search)
          .onChange((value: string) => {
            this.keyword = value;
          })
          .onSubmit(() => {
            this.startSearch();
          })
        Text('搜索')
          .fontSize(14)
          .fontColor('#E4557A')
          .padding({ left: 12, right: 4, top: 8, bottom: 8 })
          .onClick(() => {
            this.startSearch();
          })
      }
      .width('100%')
      .padding({ left: 16, right: 12, top: 12, bottom: 12 })

      if (!this.searched) {
        Scroll() {
          Column() {
            Text('热门搜索')
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor('#2B2226')
              .width('100%')
              .margin({ top: 12, bottom: 12 })
            Flex({ wrap: FlexWrap.Wrap }) {
              ForEach(this.hot, (word: string, index: number) => {
                Text(word)
                  .fontSize(13)
                  .fontColor('#6F5D64')
                  .backgroundColor('#FFFFFF')
                  .borderRadius(16)
                  .padding({ left: 14, right: 14, top: 8, bottom: 8 })
                  .margin({ right: 10, bottom: 10 })
                  .onClick(() => {
                    this.keyword = word;
                    this.startSearch();
                  })
              }, (word: string, index: number): string => index.toString() + word)
            }
            .width('100%')
          }
          .width('100%')
          .padding({ left: 16, right: 16 })
          .alignItems(HorizontalAlign.Start)
        }
        .layoutWeight(1)
        .width('100%')
        .scrollBar(BarState.Off)
      } else if (this.loading && this.results.length === 0) {
        Column() {
          LoadingProgress()
            .width(40)
            .height(40)
            .color('#E4557A')
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else if (this.error.length > 0 && this.results.length === 0) {
        Column() {
          Text(this.error)
            .fontSize(14)
            .fontColor('#9A8C91')
          Text('重试')
            .fontSize(14)
            .fontColor('#E4557A')
            .margin({ top: 12 })
            .onClick(() => {
              this.searchPage(true);
            })
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else if (this.results.length === 0) {
        Column() {
          Text('没有找到相关歌曲')
            .fontSize(14)
            .fontColor('#9A8C91')
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        Row() {
          Text('共 ' + this.total.toString() + ' 首')
            .fontSize(12)
            .fontColor('#B5A6AC')
        }
        .width('100%')
        .padding({ left: 16, right: 16, bottom: 6 })

        List() {
          ForEach(this.results, (song: Song, index: number) => {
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
          if (this.hasMore) {
            ListItem() {
              Text(this.loading ? '加载中…' : '加载更多')
                .fontSize(13)
                .fontColor('#E4557A')
                .width('100%')
                .textAlign(TextAlign.Center)
                .padding({ top: 14, bottom: 18 })
                .onClick(() => {
                  if (!this.loading) {
                    this.searchPage(false);
                  }
                })
            }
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
  }
}
