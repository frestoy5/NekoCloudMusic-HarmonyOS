import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import { Song } from '../model/Models';

const PREF_NAME: string = 'yuefanbox';
const KEY_COOKIE: string = 'cookie';
const KEY_FAVORITES: string = 'favorites';

export class AppStore {
  private static pref: preferences.Preferences | null = null;
  private static initPromise: Promise<void> | null = null;
  private static cookie: string = '';
  private static favorites: Song[] = [];

  static setDefaults(): void {
    AppStorage.setOrCreate<string>('cookie', '');
    AppStorage.setOrCreate<Song[]>('favorites', []);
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

  static async toggleFavorite(song: Song): Promise<boolean> {
    const exists: boolean = AppStore.isFavorite(song.id);
    let next: Song[] = [];
    if (exists) {
      next = AppStore.favorites.filter((item: Song): boolean => item.id !== song.id);
    } else {
      next = [song].concat(AppStore.favorites);
    }
    AppStore.favorites = next;
    AppStorage.setOrCreate<Song[]>('favorites', next);
    await AppStore.persist(KEY_FAVORITES, JSON.stringify(next));
    return !exists;
  }
}

