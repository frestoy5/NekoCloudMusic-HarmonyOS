import { LyricLine, Song } from '../model/Models';
import { NeteaseApi } from '../net/NeteaseApi';
import { PlayerController } from '../player/PlayerController';
import { AppStore } from '../store/AppStore';
import { formatDuration, imageUrl } from '../util/Format';
import { lyricIndexAt } from '../util/Lrc';
import { promptAction } from '@kit.ArkUI';
import { AppColors } from '../theme/Theme';
import { CircleIconButton } from '../components/CircleIconButton';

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
  @State lyrics: LyricLine[] = [];
  @State lyricIndex: number = -1;
  @State showLyrics: boolean = false;
  @State queue: Song[] = [];
  @State dragging: boolean = false;
  @State dragValue: number = 0;
  private scroller: Scroller = new Scroller();
  private lyricToken: number = 0;

  aboutToAppear(): void {
    this.loadLyrics();
    if (this.showQueue) {
      this.queue = PlayerController.get().getQueue();
    }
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

  private modeIcon(): Resource {
    if (this.playMode === 1) {
      return $r('app.media.ic_repeat_one');
    }
    if (this.playMode === 2) {
      return $r('app.media.ic_shuffle');
    }
    return $r('app.media.ic_repeat');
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

  private lyricButtonIcon(): Resource {
    return this.showLyrics ? $r('app.media.ic_album') : $r('app.media.ic_lyrics');
  }

  private lyricButtonText(): string {
    return this.showLyrics ? '封面' : '歌词';
  }

  @Builder
  TopBar() {
    Row() {
      CircleIconButton({
        icon: $r('app.media.ic_expand_more'),
        iconColor: AppColors.text,
        bgColor: '#CCFFFFFF',
        buttonSize: 42,
        iconSize: 26,
        onTap: () => {
          this.onClose();
        }
      })
      Text('正在播放')
        .fontSize(14)
        .fontColor(AppColors.textSecondary)
        .layoutWeight(1)
        .textAlign(TextAlign.Center)
      CircleIconButton({
        icon: this.currentFav() ? $r('app.media.ic_favorite') : $r('app.media.ic_favorite_border'),
        iconColor: this.currentFav() ? AppColors.primary : AppColors.textSecondary,
        bgColor: '#CCFFFFFF',
        buttonSize: 42,
        iconSize: 22,
        onTap: () => {
          this.toggleFavorite();
        }
      })
    }
    .width('100%')
    .height(56)
    .padding({ left: 16, right: 16 })
    .alignItems(VerticalAlign.Center)
  }

  @Builder
  LyricsPanel() {
    if (this.lyrics.length === 0) {
      Column() {
        Image($r('app.media.ic_music_note'))
          .width(36)
          .height(36)
          .fillColor(AppColors.textMuted)
        Text('暂无歌词')
          .fontSize(14)
          .fontColor(AppColors.textSecondary)
          .margin({ top: 12 })
      }
      .width('100%')
      .height(300)
      .backgroundColor('#99FFFFFF')
      .borderRadius(24)
      .justifyContent(FlexAlign.Center)
    } else {
      List({ scroller: this.scroller }) {
        ForEach(this.lyrics, (line: LyricLine, index: number) => {
          ListItem() {
            Column() {
              Text(line.text)
                .fontSize(index === this.lyricIndex ? 18 : 15)
                .fontWeight(index === this.lyricIndex ? FontWeight.Bold : FontWeight.Normal)
                .fontColor(index === this.lyricIndex ? AppColors.primary : AppColors.text)
                .textAlign(TextAlign.Center)
                .width('100%')
              if (line.translation.length > 0) {
                Text(line.translation)
                  .fontSize(12)
                  .fontColor(index === this.lyricIndex ? AppColors.textSecondary : AppColors.textMuted)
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
      .backgroundColor('#99FFFFFF')
      .borderRadius(24)
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.None)
    }
  }

  @Builder
  QueuePanel() {
    Column() {
      Column() {
        Row()
          .width(38)
          .height(4)
          .borderRadius(2)
          .backgroundColor('#DDE1E8')
          .margin({ top: 8 })
        Row() {
          Text('播放队列')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.text)
          Text(' · ' + this.queue.length.toString())
            .fontSize(13)
            .fontColor(AppColors.textSecondary)
          Blank()
          CircleIconButton({
            icon: $r('app.media.ic_close'),
            iconColor: AppColors.textSecondary,
            bgColor: '#F2F3F5',
            buttonSize: 38,
            iconSize: 20,
            withShadow: false,
            onTap: () => {
              this.showQueue = false;
            }
          })
        }
        .width('100%')
        .height(52)
        .alignItems(VerticalAlign.Center)

        if (this.queue.length === 0) {
          Text('队列为空')
            .fontSize(14)
            .fontColor(AppColors.textSecondary)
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
                      .borderRadius(12)
                      .objectFit(ImageFit.Cover)
                      .backgroundColor(AppColors.surfaceAlt)
                    Column() {
                      Text(song.name)
                        .fontSize(15)
                        .fontWeight(index === this.queueIndex ? FontWeight.Bold : FontWeight.Normal)
                        .fontColor(index === this.queueIndex ? AppColors.primary : AppColors.text)
                        .maxLines(1)
                        .textOverflow({ overflow: TextOverflow.Ellipsis })
                      Text(song.artist)
                        .fontSize(12)
                        .fontColor(AppColors.textSecondary)
                        .maxLines(1)
                        .textOverflow({ overflow: TextOverflow.Ellipsis })
                        .margin({ top: 3 })
                    }
                    .layoutWeight(1)
                    .margin({ left: 12 })
                    .alignItems(HorizontalAlign.Start)
                    if (index === this.queueIndex) {
                      Image($r('app.media.ic_graphic_eq'))
                        .width(20)
                        .height(20)
                        .fillColor(AppColors.primary)
                    }
                  }
                  .width('100%')
                  .padding({ top: 8, bottom: 8 })
                  .alignItems(VerticalAlign.Center)
                  .onClick(() => {
                    this.showQueue = false;
                    PlayerController.get().playAt(index);
                  })
                  if (index < this.queue.length - 1) {
                    Divider()
                      .strokeWidth(0.5)
                      .color(AppColors.divider)
                      .margin({ left: 56 })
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
      .backgroundColor(AppColors.surface)
      .borderRadius({ topLeft: 28, topRight: 28 })
      .padding({ left: 20, right: 20, top: 6, bottom: 10 })
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.End)
    .backgroundColor(AppColors.overlay)
  }

  build() {
    Stack() {
      if (this.currentSong !== null) {
        Image(this.songCover())
          .width('100%')
          .height('100%')
          .objectFit(ImageFit.Cover)
          .blur(55)
          .opacity(0.5)
          .scale({ x: 1.25, y: 1.25 })
      }

      Column() {
        this.TopBar()

        if (this.currentSong === null) {
          Column() {
            Image($r('app.media.ic_music_note'))
              .width(58)
              .height(58)
              .fillColor(AppColors.textMuted)
            Text('还没有正在播放的歌曲')
              .fontSize(15)
              .fontColor(AppColors.textSecondary)
              .margin({ top: 16 })
          }
          .width('100%')
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
        } else {
          Column() {
            if (this.showLyrics) {
              this.LyricsPanel()
            } else {
              Column() {
                Image(this.songCover())
                  .width(280)
                  .height(280)
                  .borderRadius(30)
                  .objectFit(ImageFit.Cover)
                  .backgroundColor(AppColors.surfaceAlt)
                  .shadow({ radius: 30, color: '#26000000', offsetX: 0, offsetY: 14 })
              }
              .width('100%')
              .height(300)
              .justifyContent(FlexAlign.Center)
            }

            Text(this.songName())
              .fontSize(22)
              .fontWeight(FontWeight.Bold)
              .fontColor(AppColors.text)
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .margin({ top: 18 })
              .width('100%')
              .textAlign(TextAlign.Center)
            Text(this.songArtist())
              .fontSize(13)
              .fontColor(AppColors.textSecondary)
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .margin({ top: 6 })
              .width('100%')
              .textAlign(TextAlign.Center)
            if (!this.showLyrics) {
              Text(this.currentLyricText().length > 0 ? this.currentLyricText() : ' ')
                .fontSize(13)
                .fontColor(AppColors.primary)
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
                .width('100%')
                .textAlign(TextAlign.Center)
                .margin({ top: 10 })
            }
            Row() {
              Image(this.lyricButtonIcon())
                .width(16)
                .height(16)
                .fillColor(AppColors.primary)
              Text(this.lyricButtonText())
                .fontSize(13)
                .fontColor(AppColors.primary)
                .margin({ left: 5 })
            }
            .padding({ left: 14, right: 14, top: 7, bottom: 7 })
            .backgroundColor('#CCFFFFFF')
            .borderRadius(18)
            .margin({ top: 10 })
            .alignItems(VerticalAlign.Center)
            .onClick(() => {
              this.toggleLyrics();
            })

            Blank()

            Slider({
              value: this.dragging ? this.dragValue : this.positionMs,
              min: 0,
              max: this.durationMs > 0 ? this.durationMs : 1,
              step: 100,
              style: SliderStyle.OutSet
            })
              .width('100%')
              .selectedColor(AppColors.primary)
              .trackColor('#DDE2EA')
              .blockColor('#FFFFFF')
              .blockBorderColor(AppColors.primary)
              .blockBorderWidth(2)
              .blockSize({ width: 16, height: 16 })
              .trackThickness(4)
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
                .fontColor(AppColors.textSecondary)
              Blank()
              Text(formatDuration(this.durationMs))
                .fontSize(11)
                .fontColor(AppColors.textSecondary)
            }
            .width('100%')
            .margin({ top: 2 })

            Row() {
              CircleIconButton({
                icon: this.modeIcon(),
                iconColor: AppColors.textSecondary,
                bgColor: '#CCFFFFFF',
                buttonSize: 42,
                iconSize: 22,
                onTap: () => {
                  this.cycleMode();
                }
              })
              Row() {
                Image($r('app.media.ic_skip_previous'))
                  .width(34)
                  .height(34)
                  .fillColor(AppColors.text)
              }
              .width(56)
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
                    .color('#FFFFFF')
                } else {
                  Image(this.isPlaying ? $r('app.media.ic_pause') : $r('app.media.ic_play_arrow'))
                    .width(32)
                    .height(32)
                    .fillColor('#FFFFFF')
                }
              }
              .type(ButtonType.Circle)
              .width(72)
              .height(72)
              .padding(0)
              .backgroundColor(AppColors.primary)
              .shadow({ radius: 24, color: '#40FF3B5C', offsetX: 0, offsetY: 10 })
              .onClick(() => {
                PlayerController.get().toggle();
              })
              Row() {
                Image($r('app.media.ic_skip_next'))
                  .width(34)
                  .height(34)
                  .fillColor(AppColors.text)
              }
              .width(56)
              .height(56)
              .justifyContent(FlexAlign.Center)
              .alignItems(VerticalAlign.Center)
              .onClick(() => {
                PlayerController.get().next(false);
              })
              CircleIconButton({
                icon: $r('app.media.ic_queue_music'),
                iconColor: AppColors.textSecondary,
                bgColor: '#CCFFFFFF',
                buttonSize: 42,
                iconSize: 22,
                onTap: () => {
                  this.openQueue();
                }
              })
            }
            .width('100%')
            .justifyContent(FlexAlign.SpaceBetween)
            .alignItems(VerticalAlign.Center)
            .margin({ top: 8 })
          }
          .width('100%')
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Center)
        }
      }
      .width('100%')
      .height('100%')
      .padding({ left: 20, right: 20, top: 4, bottom: 16 })
      .backgroundColor('#BFF2F3F5')

      if (this.showQueue) {
        this.QueuePanel()
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppColors.bg)
  }
}

