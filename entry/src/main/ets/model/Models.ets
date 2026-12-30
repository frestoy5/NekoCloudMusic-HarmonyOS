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

export interface Playlist {
  id: string;
  name: string;
  cover: string;
  intro: string;
  author: string;
  playCount: number;
  songCount: number;
  special: boolean;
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
    special: false
  };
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
