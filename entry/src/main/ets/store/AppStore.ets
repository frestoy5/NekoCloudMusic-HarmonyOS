import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import { Song, songKey } from '../model/Models';

const PREF_NAME: string = 'yuefanbox';
const KEY_COOKIE: string = 'cookie';
const KEY_FAVORITES: string = 'favorites';
const KEY_QUALITY: string = 'quality';
const KEY_BACKGROUND_PLAY: string = 'backgroundPlay';
const KEY_RECENT: string = 'recentSongs';
const KEY_SOURCE_COOKIES: string = 'sourceCookies';
const KEY_SOURCE_QUALITY: string = 'sourceQualities';
const KEY_SEARCH_HISTORY: string = 'searchHistory';
const KEY_THEME_MODE: string = 'themeMode';

export class AppStore {
  private static pref: preferences.Preferences | null = null;
  private static initPromise: Promise<void> | null = null;
  private static cookie: string = '';
  private static favorites: Song[] = [];
  private static quality: string = 'exhigh';
  private static backgroundPlay: boolean = true;
  private static recentSongs: Song[] = [];
  private static sourceCookies: Record<string, string> = {};
  private static sourceQualities: Record<string, string> = {};
  private static searchHistory: string[] = [];
  private static themeMode: string = 'system';

  static setDefaults(): void {
    AppStorage.setOrCreate<string>('cookie', '');
    AppStorage.setOrCreate<Song[]>('favorites', []);
    AppStorage.setOrCreate<Song[]>('recentSongs', []);
    AppStorage.setOrCreate<number>('searchHistoryVersion', 0);
    AppStorage.setOrCreate<string>('themeMode', 'system');
    AppStorage.setOrCreate<string>('nickname', '');
    AppStorage.setOrCreate<string>('avatar', '');
    AppStorage.setOrCreate<string>('userId', '');
    AppStorage.setOrCreate<Song | null>('currentSong', null);
    AppStorage.setOrCreate<boolean>('isPlaying', false);
    AppStorage.setOrCreate<boolean>('showPlayer', false);
    AppStorage.setOrCreate<boolean>('loadingSong', false);
    AppStorage.setOrCreate<number>('positionMs', 0);
    AppStorage.setOrCreate<number>('durationMs', 0);
    AppStorage.setOrCreate<number>('playMode', 0);
    AppStorage.setOrCreate<number>('queueIndex', -1);
    AppStorage.setOrCreate<number>('queueSize', 0);
    AppStorage.setOrCreate<boolean>('showQueue', false);
    AppStorage.setOrCreate<string>('quality', 'exhigh');
    AppStorage.setOrCreate<boolean>('backgroundPlay', true);
  }

  static init(context: common.UIAbilityContext): Promise<void> {
    if (AppStore.initPromise !== null) {
      return AppStore.initPromise;
    }
    AppStore.setDefaults();
    AppStore.initPromise = AppStore.load(context);
    return AppStore.initPromise;
  }

  private static async load(context: common.UIAbilityContext): Promise<void> {
    try {
      const pref: preferences.Preferences = await preferences.getPreferences(context, PREF_NAME);
      AppStore.pref = pref;
      const cookie: string = await pref.get(KEY_COOKIE, '') as string;
      AppStore.cookie = cookie;
      AppStorage.setOrCreate<string>('cookie', cookie);
      const favoriteJson: string = await pref.get(KEY_FAVORITES, '') as string;
      if (favoriteJson.length > 0) {
        try {
          const list: Song[] = JSON.parse(favoriteJson) as Song[];
          AppStore.favorites = list;
          AppStorage.setOrCreate<Song[]>('favorites', list);
        } catch (err) {
          console.error('Failed to restore favorites: ' + JSON.stringify(err));
        }
      }
      const quality: string = await pref.get(KEY_QUALITY, 'exhigh') as string;
      if (quality.length > 0) {
        AppStore.quality = quality;
        AppStorage.setOrCreate<string>('quality', quality);
      }
      const backgroundText: string = await pref.get(KEY_BACKGROUND_PLAY, 'true') as string;
      const backgroundPlay: boolean = backgroundText !== 'false';
      AppStore.backgroundPlay = backgroundPlay;
      AppStorage.setOrCreate<boolean>('backgroundPlay', backgroundPlay);
      const recentJson: string = await pref.get(KEY_RECENT, '') as string;
      if (recentJson.length > 0) {
        try {
          const recent: Song[] = JSON.parse(recentJson) as Song[];
          AppStore.recentSongs = recent;
          AppStorage.setOrCreate<Song[]>('recentSongs', recent);
        } catch (err) {
          console.error('Failed to restore recent songs: ' + JSON.stringify(err));
        }
      }
      const cookiesJson: string = await pref.get(KEY_SOURCE_COOKIES, '') as string;
      if (cookiesJson.length > 0) {
        try {
          AppStore.sourceCookies = JSON.parse(cookiesJson) as Record<string, string>;
        } catch (err) {
          console.error('Failed to restore source cookies: ' + JSON.stringify(err));
        }
      }
      const qualityJson: string = await pref.get(KEY_SOURCE_QUALITY, '') as string;
      if (qualityJson.length > 0) {
        try {
          AppStore.sourceQualities = JSON.parse(qualityJson) as Record<string, string>;
        } catch (err) {
          console.error('Failed to restore source qualities: ' + JSON.stringify(err));
        }
      }
      const themeMode: string = await pref.get(KEY_THEME_MODE, 'system') as string;
      AppStore.themeMode = themeMode.length > 0 ? themeMode : 'system';
      AppStorage.setOrCreate<string>('themeMode', AppStore.themeMode);
      const historyJson: string = await pref.get(KEY_SEARCH_HISTORY, '') as string;
      if (historyJson.length > 0) {
        try {
          AppStore.searchHistory = JSON.parse(historyJson) as string[];
        } catch (err) {
          console.error('Failed to restore search history: ' + JSON.stringify(err));
        }
      }
    } catch (err) {
      console.error('Failed to load preferences: ' + JSON.stringify(err));
    }
  }

  private static async persist(key: string, value: string): Promise<void> {
    if (AppStore.pref === null) {
      return;
    }
    try {
      await AppStore.pref.put(key, value);
      await AppStore.pref.flush();
    } catch (err) {
      console.error('Failed to persist ' + key + ': ' + JSON.stringify(err));
    }
  }

  static getCookie(): string {
    return AppStore.cookie;
  }

  static async setCookie(cookie: string): Promise<void> {
    AppStore.cookie = cookie;
    AppStorage.setOrCreate<string>('cookie', cookie);
    AppStorage.setOrCreate<string>('nickname', '');
    AppStorage.setOrCreate<string>('avatar', '');
    AppStorage.setOrCreate<string>('userId', '');
    await AppStore.persist(KEY_COOKIE, cookie);
  }

  static getFavorites(): Song[] {
    return AppStore.favorites;
  }

  static isFavorite(songId: string): boolean {
    return AppStore.favorites.some((song: Song): boolean => song.id === songId);
  }

  static isFavoriteSong(song: Song): boolean {
    const key: string = songKey(song);
    return AppStore.favorites.some((item: Song): boolean => songKey(item) === key);
  }

  static async toggleFavorite(song: Song): Promise<boolean> {
    const key: string = songKey(song);
    const exists: boolean = AppStore.favorites.some((item: Song): boolean => songKey(item) === key);
    let next: Song[] = [];
    if (exists) {
      next = AppStore.favorites.filter((item: Song): boolean => songKey(item) !== key);
    } else {
      next = [song].concat(AppStore.favorites);
    }
    AppStore.favorites = next;
    AppStorage.setOrCreate<Song[]>('favorites', next);
    await AppStore.persist(KEY_FAVORITES, JSON.stringify(next));
    return !exists;
  }

  static getQuality(): string {
    return AppStore.quality;
  }

  static qualityLabel(quality: string): string {
    if (quality === 'standard') {
      return '标准';
    }
    if (quality === 'higher') {
      return '较高';
    }
    return '高品质';
  }

  static qualityBr(): number {
    if (AppStore.quality === 'standard') {
      return 128000;
    }
    if (AppStore.quality === 'higher') {
      return 192000;
    }
    return 320000;
  }

  static async setQuality(quality: string): Promise<void> {
    AppStore.quality = quality;
    AppStorage.setOrCreate<string>('quality', quality);
    await AppStore.persist(KEY_QUALITY, quality);
  }

  static nextQuality(): string {
    if (AppStore.quality === 'exhigh') {
      return 'standard';
    }
    if (AppStore.quality === 'standard') {
      return 'higher';
    }
    return 'exhigh';
  }

  static async setBackgroundPlay(enabled: boolean): Promise<void> {
    AppStore.backgroundPlay = enabled;
    AppStorage.setOrCreate<boolean>('backgroundPlay', enabled);
    await AppStore.persist(KEY_BACKGROUND_PLAY, enabled ? 'true' : 'false');
  }

  static async clearFavorites(): Promise<void> {
    AppStore.favorites = [];
    AppStorage.setOrCreate<Song[]>('favorites', []);
    await AppStore.persist(KEY_FAVORITES, '[]');
  }

  /** 各数据源的登录 Cookie（网易云单独走 [getCookie]）。 */
  static getSourceCookie(source: string): string {
    if (source === 'netease') {
      return AppStore.cookie;
    }
    const value: string | undefined = AppStore.sourceCookies[source];
    return value !== undefined ? value : '';
  }

  static async setSourceCookie(source: string, cookie: string): Promise<void> {
    if (source === 'netease') {
      return AppStore.setCookie(cookie);
    }
    const next: Record<string, string> = {};
    const keys: string[] = Object.keys(AppStore.sourceCookies);
    for (let i = 0; i < keys.length; i++) {
      if (keys[i] !== source) {
        next[keys[i]] = AppStore.sourceCookies[keys[i]];
      }
    }
    if (cookie.length > 0) {
      next[source] = cookie;
    }
    AppStore.sourceCookies = next;
    await AppStore.persist(KEY_SOURCE_COOKIES, JSON.stringify(next));
  }

  static isSourceLoggedIn(source: string): boolean {
    return AppStore.getSourceCookie(source).length > 0;
  }

  /** 各源音质档位：standard/higher/exhigh/lossless/hires（未单独设置时跟随全局）。 */
  static getSourceQuality(source: string): string {
    const value: string | undefined = AppStore.sourceQualities[source];
    if (value !== undefined && value.length > 0) {
      return value;
    }
    if (AppStore.quality === 'standard') {
      return '128';
    }
    if (AppStore.quality === 'higher') {
      return '320';
    }
    return 'lossless';
  }

  static async setSourceQuality(source: string, quality: string): Promise<void> {
    AppStore.sourceQualities[source] = quality;
    await AppStore.persist(KEY_SOURCE_QUALITY, JSON.stringify(AppStore.sourceQualities));
  }

  static getThemeMode(): string {
    return AppStore.themeMode;
  }

  static async setThemeMode(mode: string): Promise<void> {
    AppStore.themeMode = mode;
    AppStorage.setOrCreate<string>('themeMode', mode);
    await AppStore.persist(KEY_THEME_MODE, mode);
  }

  static getSearchHistory(): string[] {
    return AppStore.searchHistory.slice();
  }

  static async addSearchHistory(keyword: string): Promise<void> {
    const word: string = keyword.trim();
    if (word.length === 0) {
      return;
    }
    const next: string[] = [word].concat(
      AppStore.searchHistory.filter((item: string): boolean => item !== word)
    ).slice(0, 30);
    AppStore.searchHistory = next;
    AppStorage.setOrCreate<number>('searchHistoryVersion', Date.now());
    await AppStore.persist(KEY_SEARCH_HISTORY, JSON.stringify(next));
  }

  static async clearSearchHistory(): Promise<void> {
    AppStore.searchHistory = [];
    AppStorage.setOrCreate<number>('searchHistoryVersion', Date.now());
    await AppStore.persist(KEY_SEARCH_HISTORY, '[]');
  }

  static async recordRecent(song: Song): Promise<void> {
    if (song.id.length === 0) {
      return;
    }
    const key: string = songKey(song);
    const next: Song[] = [song].concat(
      AppStore.recentSongs.filter((item: Song): boolean => songKey(item) !== key)
    ).slice(0, 100);
    AppStore.recentSongs = next;
    AppStorage.setOrCreate<Song[]>('recentSongs', next);
    await AppStore.persist(KEY_RECENT, JSON.stringify(next));
  }
}
