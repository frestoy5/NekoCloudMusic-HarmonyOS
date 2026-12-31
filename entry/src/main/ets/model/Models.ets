export interface Song {
  id: string;
  name: string;
  artist: string;
  artistId: string;
  albumId: string;
  albumName: string;
  cover: string;
  durationMs: number;
  vip: boolean;
  source: string;
  /** 该源取链用的附加参数：酷狗=FileHash，B 站=bvid。 */
  playId?: string;
  playSubId?: string;
  artistIds?: string[];
  isCloudDrive?: boolean;
  videoAid?: number;
  playCount?: number;
  publishedText?: string;
  sourceSongId?: string;
  customSourceId?: string;
}

export function emptySong(): Song {
  return {
    id: '',
    name: '',
    artist: '',
    artistId: '',
    albumId: '',
    albumName: '',
    cover: '',
    durationMs: 0,
    vip: false,
    source: 'netease'
  };
}

/** 跨源唯一的稳定键（队列去重、收藏、列表 key 都用它）。 */
export function songKey(song: Song): string {
  const source: string = song.source !== undefined && song.source.length > 0 ? song.source : 'netease';
  return source + ':' + song.id;
}

export interface Playlist {
  id: string;
  name: string;
  cover: string;
  intro: string;
  author: string;
  playCount: number;
  songCount: number;
  special: boolean;
  source?: string;
}

export function emptyPlaylist(): Playlist {
  return {
    id: '',
    name: '',
    cover: '',
    intro: '',
    author: '',
    playCount: 0,
    songCount: 0,
    special: false,
    source: 'netease'
  };
}

export function playlistKey(playlist: Playlist): string {
  const source: string = playlist.source !== undefined && playlist.source.length > 0 ? playlist.source : 'netease';
  return source + ':' + playlist.id;
}

export interface PlaylistWithSongs {
  playlist: Playlist;
  songs: Song[];
}

export interface LyricLine {
  timeMs: number;
  text: string;
  translation: string;
}

export interface ResolveResult {
  url: string;
  error: string;
  source?: string;
}

export interface SearchPage {
  songs: Song[];
  total: number;
  hasMore: boolean;
}

export interface UserInfo {
  userId: string;
  nickname: string;
  avatar: string;
}
