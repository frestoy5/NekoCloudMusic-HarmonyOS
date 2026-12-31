import { Song, songKey } from '../model/Models';

export interface SelectionAction {
  id: string;
  label: string;
  /** 红字主操作排在最后（lxmusic SelectionActions 同一口径）。 */
  primary: boolean;
}

interface SelectionSession {
  active: boolean;
  ids: string[];
  actions: SelectionAction[];
  onToggle: (song: Song) => void;
  onAction: (actionId: string, songs: Song[]) => void;
  onExit: () => void;
}

/**
 * 全局多选会话：同一时刻只可能有一个页面在多选。
 * 页面在进入多选时写入会话，aboutToDisappear 收走；底栏/顶栏读 AppStorage 订阅值。
 */
export class SelectSession {
  private static session: SelectionSession | null = null;

  static enter(
    songs: Song[],
    actions: SelectionAction[],
    onToggle: (song: Song) => void,
    onAction: (actionId: string, songs: Song[]) => void,
    onExit: () => void
  ): void {
    SelectSession.session = {
      active: true,
      ids: songs.map((song: Song): string => songKey(song)),
      actions: actions,
      onToggle: onToggle,
      onAction: onAction,
      onExit: onExit
    };
    AppStorage.setOrCreate<boolean>('selectActive', true);
    AppStorage.setOrCreate<number>('selectCount', SelectSession.session.ids.length);
  }

  static isActive(): boolean {
    return SelectSession.session !== null && SelectSession.session.active;
  }

  static contains(song: Song): boolean {
    const session: SelectionSession | null = SelectSession.session;
    if (session === null) {
      return false;
    }
    const key: string = songKey(song);
    return session.ids.indexOf(key) >= 0;
  }

  static count(): number {
    const session: SelectionSession | null = SelectSession.session;
    return session !== null ? session.ids.length : 0;
  }

  static selectedSongs(pool: Song[]): Song[] {
    const session: SelectionSession | null = SelectSession.session;
    if (session === null) {
      return [];
    }
    return pool.filter((song: Song): boolean => session.ids.indexOf(songKey(song)) >= 0);
  }

  static toggle(song: Song): void {
    const session: SelectionSession | null = SelectSession.session;
    if (session === null) {
      return;
    }
    const key: string = songKey(song);
    const index: number = session.ids.indexOf(key);
    if (index >= 0) {
      session.ids.splice(index, 1);
    } else {
      session.ids.push(key);
    }
    AppStorage.setOrCreate<number>('selectCount', session.ids.length);
    if (session.ids.length === 0) {
      SelectSession.exit();
    }
  }

  static actions(): SelectionAction[] {
    const session: SelectionSession | null = SelectSession.session;
    return session !== null ? session.actions : [];
  }

  static runAction(actionId: string, pool: Song[]): void {
    const session: SelectionSession | null = SelectSession.session;
    if (session === null) {
      return;
    }
    session.onAction(actionId, SelectSession.selectedSongs(pool));
    SelectSession.exit();
  }

  static exit(): void {
    const session: SelectionSession | null = SelectSession.session;
    if (session !== null && session.onExit !== undefined) {
      session.onExit();
    }
    SelectSession.session = null;
    AppStorage.setOrCreate<boolean>('selectActive', false);
    AppStorage.setOrCreate<number>('selectCount', 0);
  }
}
