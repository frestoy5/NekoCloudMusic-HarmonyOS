import { Song } from '../model/Models';
import { NeteaseApi } from '../net/NeteaseApi';
import { AppStore } from '../store/AppStore';
import { PlayerController } from '../player/PlayerController';
import { promptAction } from '@kit.ArkUI';
import {
  C_BG,
  C_CARD,
  C_DIVIDER,
  C_GLASS_EDGE,
  C_GLASS_FILL,
  C_ON_ACCENT,
  C_RED,
  C_TEXT,
  C_TEXT_SUB,
  C_TEXT_WEAK
} from '../theme/Theme';
import { I_CHEVRON_LEFT, I_CHEVRON_RIGHT, I_ERROR, I_FIRE, I_SEARCH } from '../theme/Icons';
import { CircleIconButton } from '../components/CircleIconButton';
import { IconGlyph } from '../components/IconGlyph';
import { SectionHeader } from '../components/SectionHeader';
import { SongRow } from '../components/SongRow';

@Component
export struct SearchPage {
  onClose: () => void = () => {};
  initialKeyword: string = '';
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
    if (this.initialKeyword.length > 0) {
      this.keyword = this.initialKeyword;
      this.searchPage(true);
    }
  }

  private async loadHotSearch(): Promise<void> {
    try {
      this.hot = (await NeteaseApi.hotSearch()).slice(0, 10);
    } catch (err) {
      this.hot = [];
    }
  }

  private startSearch(): void {
    if (this.keyword.trim().length === 0) {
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
    this.searchPage(true);
  }

  @Builder
  StateBox(symbol: Resource, message: string, actionText: string, onAction: () => void) {
    Column({ space: 12 }) {
      IconGlyph({ symbol: symbol, iconSize: 40, color: C_TEXT_WEAK })
      Text(message)
        .fontSize(14)
        .fontColor(C_TEXT_SUB)
        .textAlign(TextAlign.Center)
      if (actionText.length > 0) {
        Button(actionText)
          .height(38)
          .fontSize(14)
          .fontColor(C_ON_ACCENT)
          .backgroundColor(C_RED)
          .borderRadius(19)
          .padding({ left: 21, right: 21 })
          .onClick(() => {
            onAction();
          })
      }
    }
    .width('100%')
    .padding({ top: 40, bottom: 40 })
    .alignItems(HorizontalAlign.Center)
  }

  build() {
    Column() {
      Row({ space: 10 }) {
        CircleIconButton({
          icon: I_CHEVRON_LEFT,
          iconSize: 22,
          buttonSize: 40,
          bgColor: C_GLASS_FILL,
          edgeColor: C_GLASS_EDGE,
          onTap: () => {
            this.onClose();
          }
        })
        Row() {
          IconGlyph({ symbol: I_SEARCH, iconSize: 19, color: C_TEXT_SUB })
          TextInput({ placeholder: '搜索歌曲、歌手', text: this.keyword })
            .layoutWeight(1)
            .height(42)
            .fontSize(15)
            .fontColor(C_TEXT)
            .placeholderColor(C_TEXT_WEAK)
            .backgroundColor('#00000000')
            .padding({ left: 8, right: 6 })
            .enterKeyType(EnterKeyType.Search)
            .onChange((value: string) => {
              this.keyword = value;
            })
            .onSubmit(() => {
              this.startSearch();
            })
          Button('搜索')
            .height(34)
            .fontSize(13)
            .fontColor(C_ON_ACCENT)
            .backgroundColor(C_RED)
            .borderRadius(17)
            .padding({ left: 14, right: 14 })
            .onClick(() => {
              this.startSearch();
            })
        }
        .layoutWeight(1)
        .height(44)
        .padding({ left: 12, right: 5 })
        .backgroundColor(C_CARD)
        .borderRadius(22)
        .alignItems(VerticalAlign.Center)
        .border({ width: 0.6, color: C_GLASS_EDGE })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 8, bottom: 4 })
      .alignItems(VerticalAlign.Center)

      if (!this.searched) {
        Scroll() {
          Column() {
            SectionHeader({ title: '热门搜索' })
            if (this.hot.length > 0) {
              Column() {
                Column() {
                ForEach(this.hot, (word: string, index: number) => {
                  Row() {
                    Text((index + 1).toString())
                      .fontSize(16)
                      .fontWeight(FontWeight.Bold)
                      .fontColor(index < 3 ? C_RED : C_TEXT_WEAK)
                      .width(28)
                    Text(word)
                      .fontSize(15)
                      .fontColor(C_TEXT)
                      .layoutWeight(1)
                      .maxLines(1)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                    IconGlyph({ symbol: I_CHEVRON_RIGHT, iconSize: 17, color: C_TEXT_WEAK })
                  }
                  .width('100%')
                  .padding({ left: 16, right: 12, top: 13, bottom: 13 })
                  .alignItems(VerticalAlign.Center)
                  .onClick(() => {
                    this.startWord(word);
                  })
                  if (index < this.hot.length - 1) {
                    Divider()
                      .strokeWidth(0.6)
                      .color(C_DIVIDER)
                      .margin({ left: 44 })
                  }
                }, (word: string, index: number): string => index.toString() + word)
              }
              .width('100%')
              .backgroundColor(C_CARD)
              .borderRadius(16)
              .clip(true)
              }
              .width('100%')
              .padding({ left: 16, right: 16 })
            } else {
              this.StateBox(I_FIRE, '暂时没有热搜', '', () => {})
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
      } else {
        if (this.results.length > 0) {
          Row() {
            Text('共 ' + this.total.toString() + ' 首')
              .fontSize(13)
              .fontColor(C_TEXT_SUB)
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 6, bottom: 4 })
        }

        if (this.loading && this.results.length === 0) {
          Column({ space: 12 }) {
            LoadingProgress()
              .width(36)
              .height(36)
              .color(C_RED)
            Text('正在搜索')
              .fontSize(14)
              .fontColor(C_TEXT_SUB)
          }
          .width('100%')
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
        } else if (this.error.length > 0 && this.results.length === 0) {
          Column() {
            this.StateBox(I_ERROR, this.error, '重试', () => {
              this.searchPage(true);
            })
          }
          .width('100%')
          .padding({ left: 16, right: 16 })
        } else if (this.results.length === 0) {
          Column() {
            this.StateBox(I_SEARCH, '没有找到相关歌曲', '', () => {})
          }
          .width('100%')
          .padding({ left: 16, right: 16 })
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
                      .color(C_RED)
                    Text('加载中')
                      .fontSize(14)
                      .fontColor(C_TEXT_SUB)
                      .margin({ left: 8 })
                  } else {
                    Text('加载更多')
                      .fontSize(14)
                      .fontColor(C_RED)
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
              Row().width('100%').height(180)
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
    .backgroundColor(C_BG)
    .alignItems(HorizontalAlign.Start)
  }
}
