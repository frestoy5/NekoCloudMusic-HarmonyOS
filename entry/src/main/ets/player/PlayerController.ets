import { media } from '@kit.MediaKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { promptAction } from '@kit.ArkUI';
import { Song } from '../model/Models';
import { NeteaseApi } from '../net/NeteaseApi';

export class PlayerController {
  private static instance: PlayerController | null = null;
  private player: media.AVPlayer | null = null;
  private queue: Song[] = [];
  private currentIndex: number = -1;
  private loadToken: number = 0;
  private playWhenPrepared: boolean = true;

  static get(): PlayerController {
    if (PlayerController.instance === null) {
      PlayerController.instance = new PlayerController();
    }
    return PlayerController.instance;
  }

  private updateQueueState(): void {
    AppStorage.setOrCreate<number>('queueIndex', this.currentIndex);
    AppStorage.setOrCreate<number>('queueSize', this.queue.length);
  }

  getQueue(): Song[] {
    return this.queue.slice();
  }

  getCurrentIndex(): number {
    return this.currentIndex;
  }

  setQueue(songs: Song[], startIndex: number): void {
    this.queue = songs.slice();
    this.updateQueueState();
    if (songs.length === 0) {
      return;
    }
    let safeIndex: number = startIndex;
    if (safeIndex < 0) {
      safeIndex = 0;
    }
    if (safeIndex >= songs.length) {
      safeIndex = songs.length - 1;
    }
    this.playAt(safeIndex);
  }

  addToQueue(song: Song): void {
    if (this.queue.length === 0) {
      this.setQueue([song], 0);
      return;
    }
    this.queue = this.queue.concat([song]);
    this.updateQueueState();
  }

  playAt(index: number): void {
    if (index < 0 || index >= this.queue.length) {
      return;
    }
    this.currentIndex = index;
    this.updateQueueState();
    const song: Song = this.queue[index];
    AppStorage.setOrCreate<Song | null>('currentSong', song);
    AppStorage.setOrCreate<number>('positionMs', 0);
    AppStorage.setOrCreate<number>('durationMs', song.durationMs);
    AppStorage.setOrCreate<boolean>('loadingSong', true);
    AppStorage.setOrCreate<boolean>('isPlaying', false);
    this.playWhenPrepared = true;
    this.loadToken += 1;
    const token: number = this.loadToken;
    this.loadUrlAndPlay(song, token);
  }

  private async loadUrlAndPlay(song: Song, token: number): Promise<void> {
    const result = await NeteaseApi.songUrl(song.id);
    if (token !== this.loadToken) {
      return;
    }
    AppStorage.setOrCreate<boolean>('loadingSong', false);
    if (result.error.length > 0 || result.url.length === 0) {
      const message: string = result.error.length > 0 ? result.error : '获取播放链接失败';
      promptAction.showToast({ message: message });
      AppStorage.setOrCreate<boolean>('isPlaying', false);
      return;
    }
    let player: media.AVPlayer;
    try {
      player = await this.ensurePlayer();
    } catch (err) {
      promptAction.showToast({ message: '播放器初始化失败' });
      AppStorage.setOrCreate<boolean>('isPlaying', false);
      return;
    }
    if (token !== this.loadToken) {
      return;
    }
    try {
      if (player.state !== 'idle') {
        await player.reset();
      }
      if (token !== this.loadToken) {
        return;
      }
      player.url = result.url;
    } catch (err) {
      const error: BusinessError = err as BusinessError;
      promptAction.showToast({ message: '播放失败：' + error.message });
      AppStorage.setOrCreate<boolean>('isPlaying', false);
    }
  }

  private async ensurePlayer(): Promise<media.AVPlayer> {
    if (this.player !== null) {
      return this.player;
    }
    const player: media.AVPlayer = await media.createAVPlayer();
    player.on('stateChange', (state: media.AVPlayerState) => {
      this.onStateChange(state);
    });
    player.on('error', (err: BusinessError) => {
      this.onError(err);
    });
    player.on('timeUpdate', (time: number) => {
      AppStorage.setOrCreate<number>('positionMs', time);
    });
    player.on('durationUpdate', (duration: number) => {
      if (duration > 0) {
        AppStorage.setOrCreate<number>('durationMs', duration);
      }
    });
    player.on('seekDone', (time: number) => {
      AppStorage.setOrCreate<number>('positionMs', time);
    });
    this.player = player;
    return player;
  }

  private onStateChange(state: media.AVPlayerState): void {
    if (state === 'initialized') {
      this.preparePlayer();
    } else if (state === 'prepared') {
      if (this.playWhenPrepared) {
        this.playPlayer();
      }
    } else if (state === 'playing') {
      AppStorage.setOrCreate<boolean>('isPlaying', true);
    } else if (state === 'paused' || state === 'stopped') {
      AppStorage.setOrCreate<boolean>('isPlaying', false);
    } else if (state === 'completed') {
      AppStorage.setOrCreate<boolean>('isPlaying', false);
      this.handleCompleted();
    } else if (state === 'error') {
      AppStorage.setOrCreate<boolean>('isPlaying', false);
    }
  }

  private async preparePlayer(): Promise<void> {
    const player: media.AVPlayer | null = this.player;
    if (player === null) {
      return;
    }
    try {
      await player.prepare();
    } catch (err) {
      this.onError(err as BusinessError);
    }
  }

  private async playPlayer(): Promise<void> {
    const player: media.AVPlayer | null = this.player;
    if (player === null) {
      return;
    }
    try {
      await player.play();
    } catch (err) {
      this.onError(err as BusinessError);
    }
  }

  private onError(err: BusinessError): void {
    AppStorage.setOrCreate<boolean>('isPlaying', false);
    AppStorage.setOrCreate<boolean>('loadingSong', false);
    promptAction.showToast({ message: '播放出错：' + err.message });
  }

  private handleCompleted(): void {
    const mode: number = AppStorage.get<number>('playMode') ?? 0;
    if (mode === 1) {
      this.replayCurrent();
    } else {
      this.next(true);
    }
  }

  private async replayCurrent(): Promise<void> {
    const player: media.AVPlayer | null = this.player;
    if (player === null) {
      return;
    }
    try {
      player.seek(0);
      await player.play();
    } catch (err) {
      this.onError(err as BusinessError);
    }
  }

  toggle(): void {
    if (this.currentIndex < 0) {
      return;
    }
    const player: media.AVPlayer | null = this.player;
    if (player === null) {
      this.playAt(this.currentIndex);
      return;
    }
    const state: media.AVPlayerState = player.state;
    if (state === 'playing') {
      this.pause();
    } else if (state === 'paused' || state === 'prepared') {
      this.playWhenPrepared = true;
      this.playPlayer();
    } else if (state === 'completed') {
      this.replayCurrent();
    } else if (state === 'initialized') {
      this.playWhenPrepared = true;
    } else if (state === 'idle') {
      this.playAt(this.currentIndex);
    }
  }

  pause(): void {
    const player: media.AVPlayer | null = this.player;
    if (player === null || player.state !== 'playing') {
      AppStorage.setOrCreate<boolean>('isPlaying', false);
      return;
    }
    player.pause().catch((err: BusinessError) => {
      this.onError(err);
    });
  }

  next(auto: boolean): void {
    if (this.queue.length === 0) {
      return;
    }
    const mode: number = AppStorage.get<number>('playMode') ?? 0;
    if (auto && mode === 1) {
      this.replayCurrent();
      return;
    }
    let nextIndex: number = 0;
    if (mode === 2 && this.queue.length > 1) {
      nextIndex = this.currentIndex;
      while (nextIndex === this.currentIndex) {
        nextIndex = Math.floor(Math.random() * this.queue.length);
      }
    } else {
      nextIndex = (this.currentIndex + 1) % this.queue.length;
    }
    this.playAt(nextIndex);
  }

  prev(): void {
    if (this.queue.length === 0) {
      return;
    }
    const position: number = AppStorage.get<number>('positionMs') ?? 0;
    if (position > 3000) {
      this.seek(0);
      return;
    }
    const prevIndex: number = this.currentIndex <= 0 ? this.queue.length - 1 : this.currentIndex - 1;
    this.playAt(prevIndex);
  }

  seek(positionMs: number): void {
    const player: media.AVPlayer | null = this.player;
    if (player === null) {
      return;
    }
    const duration: number = AppStorage.get<number>('durationMs') ?? 0;
    let target: number = positionMs;
    if (target < 0) {
      target = 0;
    }
    if (duration > 0 && target > duration) {
      target = duration;
    }
    try {
      player.seek(target);
      AppStorage.setOrCreate<number>('positionMs', target);
    } catch (err) {
      this.onError(err as BusinessError);
    }
  }

  cycleMode(): void {
    const mode: number = AppStorage.get<number>('playMode') ?? 0;
    AppStorage.setOrCreate<number>('playMode', (mode + 1) % 3);
  }

  release(): void {
    this.loadToken += 1;
    const player: media.AVPlayer | null = this.player;
    this.player = null;
    this.queue = [];
    this.currentIndex = -1;
    if (player !== null) {
      player.release().catch((err: BusinessError) => {
        console.error('Failed to release player: ' + err.message);
      });
    }
  }
}

