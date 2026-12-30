import { LyricLine, Song } from '../model/Models';
import { NeteaseApi } from '../net/NeteaseApi';
import { PlayerController } from '../player/PlayerController';
import { AppStore } from '../store/AppStore';
import { formatDuration, imageUrl } from '../util/Format';
import { lyricIndexAt } from '../util/Lrc';
import { promptAction } from '@kit.ArkUI';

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
  @StorageLink('favorites') favorites: Song[] = [];
  @State lyrics: LyricLine[] = [];
  @State lyricIndex: number = -1;
  @State showLyrics: boolean = false;
  @State showQueue: boolean = false;
  @State queue: Song[] = [];
  @State dragging: boolean = false;
  @State dragValue: number = 0;
  private scroller: Scroller = new Scroller();
  private lyricToken: number = 0;

  aboutToAppear(): void {
    this.loadLyrics();
  }

  onSongChanged(): void {
    this.lyricIndex = -1;
    this.loadLyrics();
    if (this.showQueue) {
      this.queue = PlayerController.get().getQueue();
    }
  }

  onPositionChanged(): void {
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
    const songId: string = this.currentSong.id;
    NeteaseApi.lyric(songId).then((lines: LyricLine[]) => {
      if (token !== this.lyricToken) {
        return;
      }
      this.lyrics = lines;
      this.lyricIndex = lyricIndexAt(lines, this.positionMs);
    }).catch((err: Error) => {
      console.error('Failed to load lyric: ' + err.message);
    });
  }

  private currentFav(): boolean {
    const song: Song | null = this.currentSong;
    if (song === null) {
      return false;
    }
    const songId: string = song.id;
    return this.favorites.some((item: Song): boolean => item.id === songId);
  }

  private songName(): string {
    return this.currentSong !== null ? this.currentSong.name : '';
  }

  private songArtist(): string {
    if (this.currentSong === null) {
      return '';
    }
    const album: string = this.currentSong.albumName;
    return album.length > 0 ? this.currentSong.artist + ' · ' + album : this.currentSong.artist;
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
    this.showQueue = true;
  }

  private modeText(): string {
    if (this.playMode === 1) {
      return '单曲';
    }
    if (this.playMode === 2) {
      return '随机';
    }
    return '顺序';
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

  build() {
    Stack() {
      Column() {
        Row() {
          Text('⌄')
            .fontSize(32)
            .fontColor('#2B2226')
            .width(48)
            .textAlign(TextAlign.Center)
            .onClick(() => {
              this.onClose();
            })
          Text('正在播放')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor('#2B2226')
            .layoutWeight(1)
            .textAlign(TextAlign.Center)
          if (this.currentSong !== null) {
            Text(this.currentFav() ? '♥' : '♡')
              .fontSize(24)
              .fontColor(this.currentFav() ? '#E4557A' : '#C9B8BF')
              .width(48)
              .textAlign(TextAlign.Center)
              .onClick(() => {
                this.toggleFavorite();
              })
          } else {
            Text('')
              .width(48)
          }
        }
        .width('100%')
        .height(56)
        .alignItems(VerticalAlign.Center)

        if (this.currentSong === null) {
          Column() {
            Text('♪')
              .fontSize(60)
              .fontColor('#E9C9D4')
            Text('还没有正在播放的歌曲')
              .fontSize(15)
              .fontColor('#9A8C91')
              .margin({ top: 16 })
          }
          .width('100%')
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
        } else {
          Column() {
            if (this.showLyrics) {
              if (this.lyrics.length === 0) {
                Column() {
                  Text('暂无歌词')
                    .fontSize(14)
                    .fontColor('#B5A6AC')
                }
                .width('100%')
                .height(300)
                .justifyContent(FlexAlign.Center)
              } else {
                List({ scroller: this.scroller }) {
                  ForEach(this.lyrics, (line: LyricLine, index: number) => {
                    ListItem() {
                      Column() {
                        Text(line.text)
                          .fontSize(index === this.lyricIndex ? 17 : 14)
                          .fontWeight(index === this.lyricIndex ? FontWeight.Bold : FontWeight.Normal)
                          .fontColor(index === this.lyricIndex ? '#2B2226' : '#8E7F85')
                          .textAlign(TextAlign.Center)
                          .width('100%')
                        if (line.translation.length > 0) {
                          Text(line.translation)
                            .fontSize(12)
                            .fontColor(index === this.lyricIndex ? '#B07A8A' : '#B5A6AC')
                            .textAlign(TextAlign.Center)
                            .width('100%')
                            .margin({ top: 4 })
                        }
                      }
                      .width('100%')
                      .padding({ top: 10, bottom: 10, left: 8, right: 8 })
                    }
                  }, (line: LyricLine, index: number): string => index.toString() + '-' + line.timeMs.toString())
                }
                .width('100%')
                .height(300)
                .scrollBar(BarState.Off)
                .edgeEffect(EdgeEffect.Spring)
              }
            } else {
              Column() {
                Image(this.songCover())
                  .width(280)
                  .height(280)
                  .borderRadius(24)
                  .objectFit(ImageFit.Cover)
                  .backgroundColor('#F4E7ED')
                  .shadow({ radius: 28, color: '#33E4557A', offsetX: 0, offsetY: 12 })
              }
              .width('100%')
              .height(300)
              .justifyContent(FlexAlign.Center)
            }

            Text(this.songName())
              .fontSize(22)
              .fontWeight(FontWeight.Bold)
              .fontColor('#2B2226')
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .margin({ top: 18 })
              .width('100%')
              .textAlign(TextAlign.Center)
            Row() {
              Text(this.songArtist())
                .fontSize(13)
                .fontColor('#9A8C91')
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
                .layoutWeight(1)
              Text(this.showLyrics ? '封面' : '歌词')
                .fontSize(12)
                .fontColor('#E4557A')
                .padding({ left: 12, right: 4, top: 4, bottom: 4 })
                .onClick(() => {
                  this.toggleLyrics();
                })
            }
            .width('100%')
            .margin({ top: 6 })

            if (!this.showLyrics) {
              Text(this.currentLyricText().length > 0 ? this.currentLyricText() : ' ')
                .fontSize(13)
                .fontColor('#B08B99')
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
                .width('100%')
                .textAlign(TextAlign.Center)
                .margin({ top: 10 })
            }

            Blank()

            Slider({
              value: this.dragging ? this.dragValue : this.positionMs,
              min: 0,
              max: this.durationMs > 0 ? this.durationMs : 1,
              step: 100,
              style: SliderStyle.OutSet
            })
              .width('100%')
              .blockColor('#E4557A')
              .trackColor('#F1DCE4')
              .selectedColor('#E4557A')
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
                .fontColor('#B5A6AC')
              Blank()
              Text(formatDuration(this.durationMs))
                .fontSize(11)
                .fontColor('#B5A6AC')
            }
            .width('100%')
            .margin({ top: 2 })

            Row() {
              Text(this.modeText())
                .fontSize(12)
                .fontColor('#9A8C91')
                .width(52)
                .textAlign(TextAlign.Center)
                .onClick(() => {
                  PlayerController.get().cycleMode();
                })
              Text('⏮')
                .fontSize(32)
                .fontColor('#4A3C42')
                .padding({ left: 8, right: 8 })
                .onClick(() => {
                  PlayerController.get().prev();
                })
              Blank()
              Button() {
                if (this.loadingSong) {
                  LoadingProgress()
                    .width(28)
                    .height(28)
                    .color(Color.White)
                } else {
                  Text(this.isPlaying ? '❚❚' : '▶')
                    .fontSize(24)
                    .fontColor(Color.White)
                }
              }
              .width(68)
              .height(68)
              .borderRadius(34)
              .backgroundColor('#E4557A')
              .onClick(() => {
                PlayerController.get().toggle();
              })
              Blank()
              Text('⏭')
                .fontSize(32)
                .fontColor('#4A3C42')
                .padding({ left: 8, right: 8 })
                .onClick(() => {
                  PlayerController.get().next(false);
                })
              Text('☰')
                .fontSize(22)
                .fontColor('#9A8C91')
                .width(52)
                .textAlign(TextAlign.Center)
                .onClick(() => {
                  this.openQueue();
                })
            }
            .width('100%')
            .height(84)
            .alignItems(VerticalAlign.Center)
            .margin({ top: 6 })
          }
          .width('100%')
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Center)
        }
      }
      .width('100%')
      .height('100%')
      .padding({ left: 20, right: 20, top: 6, bottom: 18 })
      .backgroundColor('#FFF7FB')

      if (this.showQueue) {
        Column() {
          Column() {
            Row() {
              Text('播放队列（' + this.queue.length.toString() + '）')
                .fontSize(16)
                .fontWeight(FontWeight.Bold)
                .fontColor('#2B2226')
              Blank()
              Text('✕')
                .fontSize(18)
                .fontColor('#9A8C91')
                .padding(8)
                .onClick(() => {
                  this.showQueue = false;
                })
            }
            .width('100%')
            .height(48)
            .alignItems(VerticalAlign.Center)

            if (this.queue.length === 0) {
              Text('队列为空')
                .fontSize(14)
                .fontColor('#9A8C91')
                .margin({ top: 30 })
            } else {
              List() {
                ForEach(this.queue, (song: Song, index: number) => {
                  ListItem() {
                    Row() {
                      Text(index === this.queueIndex ? '♪' : (index + 1).toString())
                        .fontSize(13)
                        .fontColor(index === this.queueIndex ? '#E4557A' : '#B5A6AC')
                        .width(30)
                        .textAlign(TextAlign.Center)
                      Column() {
                        Text(song.name)
                          .fontSize(14)
                          .fontColor(index === this.queueIndex ? '#E4557A' : '#2B2226')
                          .maxLines(1)
                          .textOverflow({ overflow: TextOverflow.Ellipsis })
                        Text(song.artist)
                          .fontSize(11)
                          .fontColor('#9A8C91')
                          .maxLines(1)
                          .margin({ top: 3 })
                      }
                      .layoutWeight(1)
                      .margin({ left: 8 })
                      .alignItems(HorizontalAlign.Start)
                    }
                    .width('100%')
                    .padding({ top: 10, bottom: 10 })
                    .onClick(() => {
                      this.showQueue = false;
                      PlayerController.get().playAt(index);
                    })
                  }
                }, (song: Song, index: number): string => song.id + '-' + index.toString())
              }
              .width('100%')
              .layoutWeight(1)
              .scrollBar(BarState.Off)
            }
          }
          .width('100%')
          .height('65%')
          .backgroundColor('#FFFFFF')
          .borderRadius({ topLeft: 22, topRight: 22 })
          .padding({ left: 16, right: 16, top: 6 })
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.End)
        .backgroundColor('#33000000')
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FFF7FB')
  }
}
