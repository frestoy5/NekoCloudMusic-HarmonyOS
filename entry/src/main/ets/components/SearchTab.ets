import { Song } from '../model/Models';
import { NeteaseApi } from '../net/NeteaseApi';
import { AppStore } from '../store/AppStore';
import { PlayerController } from '../player/PlayerController';
import { promptAction } from '@kit.ArkUI';
import { AppColors } from '../theme/Theme';
import { SectionHeader } from './SectionHeader';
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
  initialKeyword: string = '';
  private searchToken: number = 0;

  aboutToAppear(): void {
    this.loadHotSearch();
    if (this.initialKeyword.length > 0) {
      this.keyword = this.initialKeyword;
      this.searchPage(true);
    }
  }

  private async loadHotSearch(): Promise<void> {
    try {
      const words: string[] = await NeteaseApi.hotSearch();
      this.hot = words.slice(0, 10);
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
      this.searched = true;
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

  private startWord(word: string): void {
    this.keyword = word;
    this.startSearch();
  }

  @Builder
  HotCard() {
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
          this.startWord(word);
        })
      }, (word: string, index: number): string => index.toString() + word)
    }
    .width('100%')
    .backgroundColor(AppColors.surface)
    .borderRadius(24)
  }

  @Builder
  StateCard(icon: Resource, message: string, actionText: string, onAction: () => void) {
    Column() {
      Image(icon)
        .width(44)
        .height(44)
        .fillColor(AppColors.textMuted)
      Text(message)
        .fontSize(14)
        .fontColor(AppColors.textSecondary)
        .margin({ top: 12 })
      if (actionText.length > 0) {
        Text(actionText)
          .fontSize(14)
          .fontColor('#FFFFFF')
          .backgroundColor(AppColors.primary)
          .padding({ left: 20, right: 20, top: 8, bottom: 8 })
          .borderRadius(18)
          .margin({ top: 16 })
          .onClick(() => {
            onAction();
          })
      }
    }
    .width('100%')
    .padding({ top: 36, bottom: 36 })
    .backgroundColor(AppColors.surface)
    .borderRadius(24)
    .margin({ top: 20 })
  }

  build() {
    Column() {
      Row() {
        Text('搜索')
          .fontSize(34)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppColors.text)
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 18 })

      Row() {
        Row() {
          Image($r('app.media.ic_search'))
            .width(20)
            .height(20)
            .fillColor(AppColors.textSecondary)
          TextInput({ placeholder: '搜索歌曲、歌手', text: this.keyword })
            .layoutWeight(1)
            .height(44)
            .fontSize(16)
            .fontColor(AppColors.text)
            .placeholderColor(AppColors.textMuted)
            .backgroundColor('#00000000')
            .padding({ left: 8, right: 8 })
            .enterKeyType(EnterKeyType.Search)
            .onChange((value: string) => {
              this.keyword = value;
            })
            .onSubmit(() => {
              this.startSearch();
            })
          Button('搜索')
            .height(38)
            .fontSize(14)
            .fontColor('#FFFFFF')
            .backgroundColor(AppColors.primary)
            .borderRadius(19)
            .padding({ left: 16, right: 16 })
            .onClick(() => {
              this.startSearch();
            })
        }
        .width('100%')
        .height(52)
        .padding({ left: 14, right: 6 })
        .backgroundColor(AppColors.surface)
        .borderRadius(26)
        .shadow({ radius: 14, color: '#12000000', offsetX: 0, offsetY: 4 })
        .alignItems(VerticalAlign.Center)
      }
      .width('100%')
      .padding({ left: 20, right: 20 })
      .margin({ top: 16 })

      if (!this.searched) {
        Scroll() {
          Column() {
            SectionHeader({ title: '热门搜索' })
            if (this.hot.length > 0) {
              this.HotCard()
            } else {
              this.StateCard($r('app.media.ic_local_fire_department'), '暂时没有热搜', '', () => {})
            }
            Row()
              .height(180)
          }
          .width('100%')
          .padding({ left: 20, right: 20 })
          .alignItems(HorizontalAlign.Start)
        }
        .layoutWeight(1)
        .width('100%')
        .scrollBar(BarState.Off)
        .edgeEffect(EdgeEffect.Spring)
      } else {
        Row() {
          if (this.results.length > 0) {
            Text('共 ' + this.total.toString() + ' 首')
              .fontSize(13)
              .fontColor(AppColors.textSecondary)
          }
        }
        .width('100%')
        .padding({ left: 20, right: 20, top: 6, bottom: 4 })

        if (this.loading && this.results.length === 0) {
          Column() {
            LoadingProgress()
              .width(38)
              .height(38)
              .color(AppColors.primary)
            Text('正在搜索')
              .fontSize(14)
              .fontColor(AppColors.textSecondary)
              .margin({ top: 12 })
          }
          .width('100%')
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
        } else if (this.error.length > 0 && this.results.length === 0) {
          Column() {
            this.StateCard($r('app.media.ic_error_outline'), this.error, '重试', () => {
              this.searchPage(true);
            })
          }
          .width('100%')
          .padding({ left: 20, right: 20 })
        } else if (this.results.length === 0) {
          Column() {
            this.StateCard($r('app.media.ic_search'), '没有找到相关歌曲', '', () => {})
          }
          .width('100%')
          .padding({ left: 20, right: 20 })
        } else {
          List() {
            ForEach(this.results, (song: Song, index: number) => {
              ListItem() {
                SongRow({
                  song: song,
                  favorite: this.isFavorite(song.id),
                  showDivider: index < this.results.length - 1,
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
                Row() {
                  if (this.loading) {
                    LoadingProgress()
                      .width(18)
                      .height(18)
                      .color(AppColors.primary)
                    Text('加载中')
                      .fontSize(14)
                      .fontColor(AppColors.textSecondary)
                      .margin({ left: 8 })
                  } else {
                    Text('加载更多')
                      .fontSize(14)
                      .fontColor(AppColors.primary)
                  }
                }
                .width('100%')
                .height(56)
                .justifyContent(FlexAlign.Center)
                .alignItems(VerticalAlign.Center)
                .onClick(() => {
                  if (!this.loading) {
                    this.searchPage(false);
                  }
                })
              }
            }

            ListItem() {
              Row()
                .width('100%')
                .height(180)
            }
          }
          .width('100%')
          .layoutWeight(1)
          .scrollBar(BarState.Off)
          .edgeEffect(EdgeEffect.Spring)
        }
      }
    }
    .width('100%')
    .height('100%')
    .alignItems(HorizontalAlign.Start)
  }
}

