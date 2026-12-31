import { Song, songKey } from '../model/Models';
import { MusicApi, SourceSearchGroup } from '../net/MusicApi';
import { NeteaseApi } from '../net/NeteaseApi';
import { AppStore } from '../store/AppStore';
import { PlayerController } from '../player/PlayerController';
import { promptAction } from '@kit.ArkUI';
import {
  C_BG,
  C_CARD,
  C_DIVIDER,
  C_FILL_SOFT,
  C_GLASS_EDGE,
  C_GLASS_FILL,
  C_ON_ACCENT,
  C_RED,
  C_TEXT,
  C_TEXT_SUB,
  C_TEXT_WEAK
} from '../theme/Theme';
import { I_CHEVRON_LEFT, I_CHEVRON_RIGHT, I_ERROR, I_FIRE, I_SEARCH } from '../theme/Icons';
import { SOURCE_KUWO, SOURCE_NETEASE, SOURCE_QQ, sourceShortLabel } from '../model/Source';
import { CircleIconButton } from '../components/CircleIconButton';
import { IconGlyph } from '../components/IconGlyph';
import { SectionHeader } from '../components/SectionHeader';
import { SongRow } from '../components/SongRow';
import { tabAppear } from '../theme/Motion';
import { curves } from '@kit.ArkUI';

interface SourceChip {
  id: string;
  label: string;
}

const SEARCH_SOURCES: string[] = [SOURCE_NETEASE, SOURCE_QQ, SOURCE_KUWO];
const SOURCE_CHIPS: SourceChip[] = [
  { id: 'all', label: '全部' },
  { id: SOURCE_NETEASE, label: '网易云' },
  { id: SOURCE_QQ, label: 'QQ 音乐' },
  { id: SOURCE_KUWO, label: '酷我音乐' }
];

function normalize(value: string): string {
  return value.toLowerCase().replace(/[\s\-_/()（）\[\]【】.·]/g, '');
}

/** 合并多源结果并按「歌名 + 歌手」去重，顺序保持各源返回顺序。 */
function mergeGroups(groups: SourceSearchGroup[]): Song[] {
  const out: Song[] = [];
  const seen: string[] = [];
  for (let i = 0; i < groups.length; i++) {
    const songs: Song[] = groups[i].songs;
    for (let j = 0; j < songs.length; j++) {
      const song: Song = songs[j];
      const key: string = normalize(song.name) + '|' + normalize(song.artist);
      if (seen.indexOf(key) >= 0) {
        continue;
      }
      seen.push(key);
      out.push(song);
    }
  }
  return out;
}

@Component
export struct SearchPage {
  onClose: () => void = () => {};
  initialKeyword: string = '';
  @State keyword: string = '';
  @State source: string = 'all';
  @State groups: SourceSearchGroup[] = [];
  @State results: Song[] = [];
  @State hot: string[] = [];
  @State history: string[] = [];
  @State loading: boolean = false;
  @State searched: boolean = false;
  @State error: string = '';
  @State page: number = 1;
  @State total: number = 0;
  @State hasMore: boolean = false;
  @StorageLink('favorites') favorites: Song[] = [];
  @StorageLink('searchHistoryVersion') @Watch('reloadHistory') historyVersion: number = 0;
  private searchToken: number = 0;

  aboutToAppear(): void {
    this.reloadHistory();
    this.loadHotSearch();
    if (this.initialKeyword.length > 0) {
      this.keyword = this.initialKeyword;
      this.searchPage(true);
    }
  }

  reloadHistory(): void {
    this.history = AppStore.getSearchHistory();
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
      this.groups = [];
      this.total = 0;
      this.hasMore = false;
      this.page = 1;
    }
    const sources: string[] = this.source === 'all' ? SEARCH_SOURCES : [this.source];
    const tasks: Promise<SourceSearchGroup>[] = [];
    for (let i = 0; i < sources.length; i++) {
      tasks.push(MusicApi.searchSource(sources[i], keyword, page, 30));
    }
    const groups: SourceSearchGroup[] = await Promise.all(tasks);
    if (token !== this.searchToken) {
      return;
    }
    const merged: Song[] = mergeGroups(groups);
    if (reset) {
      this.groups = groups;
      this.results = merged;
    } else {
      this.results = this.results.concat(merged);
      this.groups = groups;
    }
    this.page = page;
    let total: number = 0;
    let hasMore: boolean = false;
    let firstError: string = '';
    for (let i = 0; i < groups.length; i++) {
      total += groups[i].total;
      if (groups[i].hasMore) {
        hasMore = true;
      }
      if (groups[i].error.length > 0 && firstError.length === 0) {
        firstError = groups[i].label + '：' + groups[i].error;
      }
    }
    this.total = total;
    this.hasMore = hasMore;
    if (merged.length === 0 && firstError.length > 0) {
      this.error = firstError;
    }
    if (reset) {
      AppStore.addSearchHistory(keyword);
    }
    this.loading = false;
  }

  private switchSource(id: string): void {
    if (this.source === id) {
      return;
    }
    animateTo({ duration: 220, curve: curves.springMotion(0.35, 0.9) }, () => {
      this.source = id;
      if (this.searched && this.keyword.trim().length > 0) {
        this.searchPage(true);
      }
    });
  }

  private isFavorite(song: Song): boolean {
    return this.favorites.some((item: Song): boolean => songKey(item) === songKey(song));
  }

  private toggleFavorite(song: Song): void {
    AppStore.toggleFavorite(song).then((added: boolean) => {
      promptAction.showToast({ message: added ? '已收藏' : '已取消收藏' });
    }).catch((err: Error) => {
      console.error('Failed to toggle favorite: ' + err.message);
    });
  }

  private playSong(song: Song): void {
    const index: number = this.results.findIndex((item: Song): boolean => songKey(item) === songKey(song));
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

  @Builder
  SourceChips() {
    Scroll() {
      Row({ space: 8 }) {
        ForEach(SOURCE_CHIPS, (chip: SourceChip) => {
          Text(chip.label)
            .fontSize(13)
            .fontColor(this.source === chip.id ? C_ON_ACCENT : C_TEXT_SUB)
            .padding({ left: 14, right: 14, top: 7, bottom: 7 })
            .backgroundColor(this.source === chip.id ? C_RED : C_FILL_SOFT)
            .borderRadius(17)
            .onClick(() => {
              this.switchSource(chip.id);
            })
        }, (chip: SourceChip): string => chip.id)
      }
      .padding({ left: 16, right: 16 })
    }
    .width('100%')
    .scrollable(ScrollDirection.Horizontal)
    .scrollBar(BarState.Off)
    .padding({ top: 4, bottom: 6 })
  }

  @Builder
  WordCard(title: string, words: string[]) {
    Column() {
      Row() {
        Text(title)
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor(C_TEXT)
        Blank()
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 10, bottom: 10 })
      if (words.length === 0) {
        Text('暂无内容')
          .fontSize(13)
          .fontColor(C_TEXT_WEAK)
          .padding({ left: 16, bottom: 14 })
      } else {
        Flex({ wrap: FlexWrap.Wrap }) {
          ForEach(words, (word: string) => {
            Text(word)
              .fontSize(13)
              .fontColor(C_TEXT)
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .padding({ left: 12, right: 12, top: 7, bottom: 7 })
              .backgroundColor(C_FILL_SOFT)
              .borderRadius(16)
              .margin({ left: 6, right: 6, bottom: 8 })
              .onClick(() => {
                this.startWord(word);
              })
          }, (word: string, index: number): string => index.toString() + word)
        }
        .width('100%')
        .padding({ left: 10, right: 10 })
      }
    }
    .width('100%')
    .backgroundColor(C_CARD)
    .borderRadius(16)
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
            if (this.history.length > 0) {
              Column() {
                this.WordCard('搜索历史', this.history)
              }
              .width('100%')
              .padding({ left: 16, right: 16, top: 4 })
            }
            Column() {
              this.WordCard('热门搜索', this.hot)
            }
            .width('100%')
            .padding({ left: 16, right: 16, top: 12 })

            Row().height(160)
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)
        }
        .width('100%')
        .layoutWeight(1)
        .scrollBar(BarState.Off)
        .edgeEffect(EdgeEffect.Spring)
      } else {
        Column() {
        this.SourceChips()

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
            ListItem() {
              Row() {
                Text('共 ' + this.total.toString() + ' 首')
                  .fontSize(13)
                  .fontColor(C_TEXT_SUB)
              }
              .width('100%')
              .padding({ left: 16, right: 16, top: 2, bottom: 6 })
            }
            ForEach(this.results, (song: Song, index: number) => {
              ListItem() {
                SongRow({
                  song: song,
                  favorite: this.isFavorite(song),
                  showDivider: index < this.results.length - 1,
                  sourceTag: this.source === 'all' ? sourceShortLabel(song.source) : '',
                  onTap: (item: Song): void => {
                    this.playSong(item);
                  },
                  onFavorite: (item: Song): void => {
                    this.toggleFavorite(item);
                  }
                })
              }
            }, (song: Song, index: number): string => songKey(song) + '-' + index.toString())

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
            if (this.source === 'all') {
              ListItem() {
                Column({ space: 6 }) {
                  ForEach(this.groups, (group: SourceSearchGroup) => {
                    Text(group.label + '：' + (group.error.length > 0 ? group.error :
                      (group.songs.length.toString() + ' 首 / 共 ' + group.total.toString() + ' 首')))
                      .fontSize(11)
                      .fontColor(group.error.length > 0 ? C_RED : C_TEXT_WEAK)
                      .width('100%')
                  }, (group: SourceSearchGroup): string => group.source)
                }
                .width('100%')
                .padding({ left: 16, right: 16, top: 6, bottom: 4 })
                .alignItems(HorizontalAlign.Start)
              }
            }

            ListItem() {
              Row().width('100%').height(170)
            }
          }
          .width('100%')
          .layoutWeight(1)
          .scrollBar(BarState.Off)
          .edgeEffect(EdgeEffect.Spring)
        }
        }
        .width('100%')
        .layoutWeight(1)
        .transition(tabAppear())
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(C_BG)
    .alignItems(HorizontalAlign.Start)
  }
}
