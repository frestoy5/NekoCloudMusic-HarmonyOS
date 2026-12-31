import { LyricLine, Song } from '../model/Models';
import { MusicApi } from '../net/MusicApi';
import { PlayerController } from '../player/PlayerController';
import { AppStore } from '../store/AppStore';
import { formatDuration, imageUrl } from '../util/Format';
import { lyricIndexAt } from '../util/Lrc';
import { promptAction } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';
import {
  C_CARD,
  C_DIVIDER,
  C_FILL_SOFT,
  C_RED,
  C_TEXT,
  C_TEXT_SUB
} from '../theme/Theme';
import {
  I_ALBUM,
  I_CHEVRON_DOWN,
  I_CLOSE,
  I_HEART,
  I_HEART_FILL,
  I_LYRICS,
  I_NEXT,
  I_PAUSE,
  I_PLAY,
  I_PREV,
  I_QUEUE,
  I_REPEAT,
  I_REPEAT_ONE,
  I_SHUFFLE,
  I_VOLUME
} from '../theme/Icons';
import { CircleIconButton } from '../components/CircleIconButton';
import { enterPlayerBars, restoreAppBars } from '../util/SystemBars';
import { sheetAppear, fadeAppear } from '../theme/Motion';
import { curves } from '@kit.ArkUI';
import { IconGlyph } from '../components/IconGlyph';

@Component
export struct PlayerPage {
  onClose: () => void = () => {};
  @StorageLink('currentSong') @Watch('onSongChanged') currentSong: Song | null = null;
  @StorageLink('isPlaying') isPlaying: boolean = false;
  @StorageLink('loadingSong') loadingSong: boolean = false;
  @StorageLink('positionMs') @Watch('onPositionChanged') positionMs: number = 0;
  @StorageLink('durationMs') durationMs: number = 0;
  @StorageLink('playMode') playMode: number = 0;
  @StorageLink('queueIndex') queueIndex: number = -1;
  @StorageLink('showQueue') showQueue: boolean = false;
  @StorageLink('favorites') favorites: Song[] = [];
  @StorageLink('quality') quality: string = 'exhigh';
  @State lyrics: LyricLine[] = [];
  @State lyricIndex: number = -1;
  @State showLyrics: boolean = true;
  @State showTranslation: boolean = true;
  @State coverPulse: boolean = false;
  @State queue: Song[] = [];
  @State dragging: boolean = false;
  @State dragValue: number = 0;
  private scroller: Scroller = new Scroller();
  private lyricToken: number = 0;

  aboutToAppear(): void {
    enterPlayerBars(getContext(this) as common.UIAbilityContext);
    this.loadLyrics();
    if (this.showQueue) {
      this.queue = PlayerController.get().getQueue();
    }
  }

  aboutToDisappear(): void {
    restoreAppBars(getContext(this) as common.UIAbilityContext);
  }

  onSongChanged(): void {
    this.lyricIndex = -1;
    this.loadLyrics();
    if (this.showQueue) {
      this.queue = PlayerController.get().getQueue();
    }
  }

  onPositionChanged(): void {
    this.coverPulse = this.isPlaying;
    const index: number = lyricIndexAt(this.lyrics, this.positionMs);
    if (index !== this.lyricIndex) {
      this.lyricIndex = index;
      if (this.showLyrics && index >= 0) {
        try {
          this.scroller.scrollToIndex(index, true, ScrollAlign.CENTER);
        } catch (err) {
          console.error('Failed to scroll lyrics: ' + JSON.stringify(err));
        }
      }
    }
  }

  private loadLyrics(): void {
    this.lyrics = [];
    this.lyricIndex = -1;
    this.lyricToken += 1;
    const token: number = this.lyricToken;
    if (this.currentSong === null) {
      return;
    }
    const song: Song = this.currentSong;
    MusicApi.lyric(song).then((lines: LyricLine[]) => {
      if (token !== this.lyricToken) {
        return;
      }
      this.lyrics = lines;
      this.lyricIndex = lyricIndexAt(lines, this.positionMs);
      if (this.showLyrics && this.lyricIndex >= 0) {
        try {
          this.scroller.scrollToIndex(this.lyricIndex, false, ScrollAlign.CENTER);
        } catch (e) {
          console.error('Failed to scroll lyric: ' + JSON.stringify(e));
        }
      }
    }).catch((err: Error) => {
      console.error('Failed to load lyric: ' + err.message);
    });
  }

  private currentFav(): boolean {
    const song: Song | null = this.currentSong;
    if (song === null) {
      return false;
    }
    return this.favorites.some((item: Song): boolean => item.id === song.id);
  }

  private songName(): string {
    return this.currentSong !== null ? this.currentSong.name : '';
  }

  private songArtist(): string {
    return this.currentSong !== null ? this.currentSong.artist : '';
  }

  private songCover(): string {
    return this.currentSong !== null ? imageUrl(this.currentSong.cover, 800) : '';
  }

  private toggleFavorite(): void {
    if (this.currentSong === null) {
      return;
    }
    AppStore.toggleFavorite(this.currentSong).then((added: boolean) => {
      promptAction.showToast({ message: added ? '已收藏' : '已取消收藏' });
    }).catch((err: Error) => {
      console.error('Failed to toggle favorite: ' + err.message);
    });
  }

  private openQueue(): void {
    this.queue = PlayerController.get().getQueue();
    animateTo({ duration: 280, curve: curves.springMotion(0.38, 0.92) }, () => {
      this.showQueue = true;
    });
  }

  private modeIcon(): Resource {
    if (this.playMode === 1) {
      return I_REPEAT_ONE;
    }
    if (this.playMode === 2) {
      return I_SHUFFLE;
    }
    return I_REPEAT;
  }

  private modeLabel(mode: number): string {
    if (mode === 1) {
      return '单曲循环';
    }
    if (mode === 2) {
      return '随机播放';
    }
    return '顺序播放';
  }

  private cycleMode(): void {
    PlayerController.get().cycleMode();
    const mode: number = AppStorage.get<number>('playMode') ?? 0;
    promptAction.showToast({ message: this.modeLabel(mode) });
  }

  private cycleQuality(): void {
    const next: string = AppStore.nextQuality();
    AppStore.setQuality(next).then(() => {
      promptAction.showToast({ message: '音质已切换为 ' + AppStore.qualityLabel(next) + '（下一首生效）' });
    }).catch((err: Error) => {
      console.error('Failed to change quality: ' + err.message);
    });
  }

  private currentLyricText(): string {
    if (this.lyrics.length === 0 || this.lyricIndex < 0 || this.lyricIndex >= this.lyrics.length) {
      return '';
    }
    return this.lyrics[this.lyricIndex].text;
  }

  private toggleLyrics(): void {
    this.showLyrics = !this.showLyrics;
    if (this.showLyrics && this.lyricIndex >= 0) {
      try {
        this.scroller.scrollToIndex(this.lyricIndex, false, ScrollAlign.CENTER);
      } catch (err) {
        console.error('Failed to scroll lyrics: ' + JSON.stringify(err));
      }
    }
  }

  @Builder
  LyricsArea() {
    Stack({ alignContent: Alignment.TopEnd }) {
      if (this.lyrics.length === 0) {
        Column({ space: 12 }) {
          IconGlyph({ symbol: I_LYRICS, iconSize: 38, color: '#80FFFFFF' })
          Text('暂无歌词')
            .fontSize(14)
            .fontColor('#99FFFFFF')
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
      } else {
        List({ scroller: this.scroller }) {
          ForEach(this.lyrics, (line: LyricLine, index: number) => {
            ListItem() {
              Column({ space: 4 }) {
                Text(line.text)
                  .fontSize(index === this.lyricIndex ? 21 : 17)
                  .fontWeight(index === this.lyricIndex ? FontWeight.Bold : FontWeight.Normal)
                  .fontColor(index === this.lyricIndex ? '#FFFFFF' : '#8CFFFFFF')
                  .textAlign(TextAlign.Center)
                  .width('100%')
                  .lineHeight(index === this.lyricIndex ? 28 : 23)
                if (this.showTranslation && line.translation.length > 0) {
                  Text(line.translation)
                    .fontSize(12)
                    .fontColor(index === this.lyricIndex ? '#A6FFFFFF' : '#66FFFFFF')
                    .textAlign(TextAlign.Center)
                    .width('100%')
                }
              }
              .width('100%')
              .padding({ top: 11, bottom: 11, left: 10, right: 10 })
            }
          }, (line: LyricLine, index: number): string => index.toString() + '-' + line.timeMs.toString())
        }
        .width('100%')
        .height('100%')
        .scrollBar(BarState.Off)
        .edgeEffect(EdgeEffect.None)
      }

      Row() {
        Text('译')
          .fontSize(13)
          .fontColor(this.showTranslation ? '#17171A' : '#FFFFFF')
      }
      .width(30)
      .height(30)
      .borderRadius(9)
      .backgroundColor(this.showTranslation ? '#F2FFFFFF' : '#33FFFFFF')
      .justifyContent(FlexAlign.Center)
      .alignItems(VerticalAlign.Center)
      .margin({ top: 6, right: 2 })
      .onClick(() => {
        this.showTranslation = !this.showTranslation;
      })
    }
    .width('100%')
    .layoutWeight(1)
    .transition(fadeAppear())
  }

  @Builder
  CoverArea() {
    Column({ space: 16 }) {
      Image(this.songCover())
        .width(270)
        .height(270)
        .borderRadius(20)
        .objectFit(ImageFit.Cover)
        .backgroundColor('#22FFFFFF')
        .shadow({ radius: 32, color: '#66000000', offsetX: 0, offsetY: 14 })
      Text(this.songName())
        .fontSize(22)
        .fontWeight(FontWeight.Bold)
        .fontColor('#FFFFFF')
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .width('100%')
        .textAlign(TextAlign.Center)
      Text(this.songArtist())
        .fontSize(13)
        .fontColor('#A6FFFFFF')
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .width('100%')
        .textAlign(TextAlign.Center)
      Text(this.currentLyricText())
        .fontSize(13)
        .fontColor('#CCFFFFFF')
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .width('100%')
        .textAlign(TextAlign.Center)
        .margin({ top: 2 })
    }
    .width('100%')
    .layoutWeight(1)
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }

  @Builder
  QueuePanel() {
    Column() {
      Column() {
        Row()
          .width(36)
          .height(4)
          .borderRadius(2)
          .backgroundColor('#DDE1E8')
          .margin({ top: 8 })
        Row() {
          Text('播放队列')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor(C_TEXT)
          Text(' · ' + this.queue.length.toString())
            .fontSize(12)
            .fontColor(C_TEXT_SUB)
          Blank()
          CircleIconButton({
            icon: I_CLOSE,
            iconSize: 18,
            buttonSize: 36,
            bgColor: C_FILL_SOFT,
            edgeColor: '#00000000',
            iconColor: C_TEXT_SUB,
            onTap: () => {
              animateTo({ duration: 200, curve: Curve.EaseOut }, () => {
                this.showQueue = false;
              });
            }
          })
        }
        .width('100%')
        .height(48)
        .alignItems(VerticalAlign.Center)

        if (this.queue.length === 0) {
          Text('队列为空')
            .fontSize(14)
            .fontColor(C_TEXT_SUB)
            .margin({ top: 30 })
        } else {
          List() {
            ForEach(this.queue, (song: Song, index: number) => {
              ListItem() {
                Column() {
                  Row() {
                    Image(imageUrl(song.cover, 120))
                      .width(44)
                      .height(44)
                      .borderRadius(10)
                      .objectFit(ImageFit.Cover)
                      .backgroundColor(C_FILL_SOFT)
                    Column({ space: 3 }) {
                      Text(song.name)
                        .fontSize(14)
                        .fontWeight(index === this.queueIndex ? FontWeight.Bold : FontWeight.Normal)
                        .fontColor(index === this.queueIndex ? C_RED : C_TEXT)
                        .maxLines(1)
                        .textOverflow({ overflow: TextOverflow.Ellipsis })
                      Text(song.artist)
                        .fontSize(11)
                        .fontColor(C_TEXT_SUB)
                        .maxLines(1)
                        .textOverflow({ overflow: TextOverflow.Ellipsis })
                    }
                    .layoutWeight(1)
                    .margin({ left: 11 })
                    .alignItems(HorizontalAlign.Start)
                    if (index === this.queueIndex) {
                      IconGlyph({ symbol: I_VOLUME, iconSize: 19, color: C_RED })
                    }
                  }
                  .width('100%')
                  .padding({ top: 8, bottom: 8 })
                  .alignItems(VerticalAlign.Center)
                  .onClick(() => {
                    animateTo({ duration: 200, curve: Curve.EaseOut }, () => {
                      this.showQueue = false;
                    });
                    PlayerController.get().playAt(index);
                  })
                  if (index < this.queue.length - 1) {
                    Divider()
                      .strokeWidth(0.6)
                      .color(C_DIVIDER)
                      .margin({ left: 55 })
                  }
                }
                .width('100%')
              }
            }, (song: Song, index: number): string => song.id + '-' + index.toString())
          }
          .width('100%')
          .layoutWeight(1)
          .scrollBar(BarState.Off)
        }
      }
      .width('100%')
      .height('62%')
      .backgroundColor(C_CARD)
      .borderRadius({ topLeft: 18, topRight: 18 })
      .padding({ left: 18, right: 18, top: 4, bottom: 10 })
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.End)
    .backgroundColor('#66000000')
    .transition(sheetAppear())
  }

  build() {
    Stack() {
      if (this.currentSong !== null) {
        Image(this.songCover())
          .width('100%')
          .height('100%')
          .objectFit(ImageFit.Cover)
          .blur(65)
          .opacity(0.6)
          .scale({ x: 1.25, y: 1.25 })
      } else {
        Row()
          .width('100%')
          .height('100%')
          .backgroundColor('#17171A')
      }
      Column()
        .width('100%')
        .height('100%')
        .linearGradient({
          angle: 180,
          colors: [['#66000000', 0.0], ['#66000000', 0.45], ['#CC000000', 1.0]]
        })

      Column() {
        Row() {
          CircleIconButton({
            icon: I_CHEVRON_DOWN,
            iconSize: 22,
            buttonSize: 40,
            bgColor: '#33FFFFFF',
            edgeColor: '#4DFFFFFF',
            iconColor: '#FFFFFF',
            onTap: () => {
              this.onClose();
            }
          })
          Text('正在播放')
            .fontSize(13)
            .fontColor('#BFFFFFFF')
            .layoutWeight(1)
            .textAlign(TextAlign.Center)
          CircleIconButton({
            icon: this.currentFav() ? I_HEART_FILL : I_HEART,
            iconSize: 22,
            buttonSize: 40,
            bgColor: '#33FFFFFF',
            edgeColor: '#4DFFFFFF',
            iconColor: this.currentFav() ? '#FF6B6B' : '#FFFFFF',
            onTap: () => {
              this.toggleFavorite();
            }
          })
        }
        .width('100%')
        .height(52)
        .padding({ left: 10, right: 10 })
        .alignItems(VerticalAlign.Center)

        if (this.currentSong === null) {
          Column({ space: 12 }) {
            IconGlyph({ symbol: I_LYRICS, iconSize: 46, color: '#80FFFFFF' })
            Text('还没有正在播放的歌曲')
              .fontSize(15)
              .fontColor('#BFFFFFFF')
          }
          .width('100%')
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
        } else {
          if (this.showLyrics) {
            this.LyricsArea()
          } else {
            this.CoverArea()
          }

          Column({ space: 2 }) {
            Slider({
              value: this.dragging ? this.dragValue : this.positionMs,
              min: 0,
              max: this.durationMs > 0 ? this.durationMs : 1,
              step: 100,
              style: SliderStyle.OutSet
            })
              .width('100%')
              .selectedColor('#FFFFFF')
              .trackColor('#33FFFFFF')
              .blockColor('#FFFFFF')
              .blockBorderWidth(0)
              .blockSize({ width: 14, height: 14 })
              .trackThickness(3)
              .onChange((value: number, mode: SliderChangeMode) => {
                if (mode === SliderChangeMode.Begin) {
                  this.dragValue = value;
                  this.dragging = true;
                } else if (mode === SliderChangeMode.Moving) {
                  this.dragValue = value;
                } else if (mode === SliderChangeMode.End || mode === SliderChangeMode.Click) {
                  this.dragging = false;
                  this.dragValue = value;
                  PlayerController.get().seek(value);
                }
              })
            Row() {
              Text(formatDuration(this.dragging ? this.dragValue : this.positionMs))
                .fontSize(11)
                .fontColor('#A6FFFFFF')
              Blank()
              Text(formatDuration(this.durationMs))
                .fontSize(11)
                .fontColor('#A6FFFFFF')
            }
            .width('100%')

            Row({ space: 4 }) {
              Text(AppStore.qualityLabel(this.quality))
                .fontSize(11)
                .fontColor('#E6FFFFFF')
              IconGlyph({ symbol: I_CHEVRON_DOWN, iconSize: 12, color: '#B3FFFFFF' })
            }
            .padding({ left: 10, right: 9, top: 4, bottom: 4 })
            .backgroundColor('#26FFFFFF')
            .borderRadius(11)
            .margin({ top: 4, bottom: 4 })
            .alignItems(VerticalAlign.Center)
            .onClick(() => {
              this.cycleQuality();
            })

            Row() {
              Row() {
                IconGlyph({ symbol: this.modeIcon(), iconSize: 24, color: '#D9FFFFFF' })
              }
              .width(42)
              .height(42)
              .justifyContent(FlexAlign.Center)
              .alignItems(VerticalAlign.Center)
              .onClick(() => {
                this.cycleMode();
              })
              Row() {
                IconGlyph({ symbol: I_PREV, iconSize: 32, color: '#FFFFFF' })
              }
              .width(54)
              .height(56)
              .justifyContent(FlexAlign.Center)
              .alignItems(VerticalAlign.Center)
              .onClick(() => {
                PlayerController.get().prev();
              })
              Button() {
                if (this.loadingSong) {
                  LoadingProgress()
                    .width(28)
                    .height(28)
                    .color('#17171A')
                } else {
                  IconGlyph({
                    symbol: this.isPlaying ? I_PAUSE : I_PLAY,
                    iconSize: 30,
                    color: '#17171A',
                    replaceEffect: true
                  })
                }
              }
              .type(ButtonType.Circle)
              .width(68)
              .height(68)
              .padding(0)
              .backgroundColor('#FFFFFF')
              .shadow({ radius: 20, color: '#33000000', offsetX: 0, offsetY: 8 })
              .onClick(() => {
                PlayerController.get().toggle();
              })
              Row() {
                IconGlyph({ symbol: I_NEXT, iconSize: 32, color: '#FFFFFF' })
              }
              .width(54)
              .height(56)
              .justifyContent(FlexAlign.Center)
              .alignItems(VerticalAlign.Center)
              .onClick(() => {
                PlayerController.get().next(false);
              })
              Row() {
                IconGlyph({ symbol: I_QUEUE, iconSize: 24, color: '#D9FFFFFF' })
              }
              .width(42)
              .height(42)
              .justifyContent(FlexAlign.Center)
              .alignItems(VerticalAlign.Center)
              .onClick(() => {
                this.openQueue();
              })
            }
            .width('100%')
            .justifyContent(FlexAlign.SpaceBetween)
            .alignItems(VerticalAlign.Center)
            .margin({ top: 6 })

            Row({ space: 22 }) {
              Row({ space: 6 }) {
                IconGlyph({
                  symbol: this.showLyrics ? I_ALBUM : I_LYRICS,
                  iconSize: 18,
                  color: '#CCFFFFFF'
                })
                Text(this.showLyrics ? '封面' : '歌词')
                  .fontSize(12)
                  .fontColor('#CCFFFFFF')
              }
              .onClick(() => {
                this.toggleLyrics();
              })

            }
            .width('100%')
            .justifyContent(FlexAlign.Center)
            .alignItems(VerticalAlign.Center)
            .margin({ top: 4 })
          }
          .width('100%')
          .padding({ top: 2 })
        }
      }
      .width('100%')
      .height('100%')
      .padding({ left: 18, right: 18, top: 2, bottom: 14 })

      if (this.showQueue) {
        this.QueuePanel()
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#17171A')
  }
}
