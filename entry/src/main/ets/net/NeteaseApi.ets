import { http } from '@kit.NetworkKit';
import { AppStore } from '../store/AppStore';
import { LyricLine, Playlist, PlaylistWithSongs, ResolveResult, SearchPage, Song, UserInfo } from '../model/Models';
import { mergeTranslation, parseLrc } from '../util/Lrc';

const BASE_URL: string = 'https://music.163.com';
const USER_AGENT: string =
  'Mozilla/5.0 (Linux; Android 10; NeriPlayer) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0.0.0 Mobile Safari/537.36';
const MAX_PLAYLIST_TRACKS: number = 500;
const DETAIL_CHUNK_SIZE: number = 50;

interface RawArtist {
  id?: number;
  name?: string;
}

interface RawAlbum {
  id?: number;
  name?: string;
  picUrl?: string;
}

interface RawSong {
  id?: number;
  name?: string;
  ar?: RawArtist[];
  artists?: RawArtist[];
  al?: RawAlbum;
  album?: RawAlbum;
  dt?: number;
  duration?: number;
  fee?: number;
}

interface RawCreator {
  nickname?: string;
  userId?: number;
}

interface RawPlaylistBase {
  id?: number;
  name?: string;
  picUrl?: string;
  coverImgUrl?: string;
  copywriter?: string;
  description?: string;
  playCount?: number;
  trackCount?: number;
  creator?: RawCreator;
  specialType?: number;
}

interface RawTrackId {
  id?: number;
}

interface RawPlaylistDetail extends RawPlaylistBase {
  tracks?: RawSong[];
  trackIds?: RawTrackId[];
}

interface CloudSearchResult {
  songs?: RawSong[];
  songCount?: number;
}

interface CloudSearchResponse {
  code?: number;
  result?: CloudSearchResult;
}

interface PersonalizedPlaylistResponse {
  result?: RawPlaylistBase[];
}

interface NewsongItem {
  song?: RawSong;
}

interface NewsongResponse {
  result?: NewsongItem[];
}

interface PlaylistDetailResponse {
  code?: number;
  playlist?: RawPlaylistDetail;
}

interface SongDetailResponse {
  songs?: RawSong[];
}

interface SongUrlItem {
  id?: number;
  url?: string | null;
  br?: number;
  fee?: number;
  payed?: number;
  freeTrialInfo?: Object | null;
}

interface SongUrlResponse {
  code?: number;
  data?: SongUrlItem[];
}

interface RawLyric {
  lyric?: string;
}

interface LyricResponse {
  code?: number;
  lrc?: RawLyric;
  tlyric?: RawLyric;
}

interface RawProfile {
  userId?: number;
  nickname?: string;
  avatarUrl?: string;
}

interface AccountResponse {
  code?: number;
  profile?: RawProfile | null;
}

interface UserPlaylistResponse {
  code?: number;
  playlist?: RawPlaylistBase[];
}

interface HotSearchItem {
  first?: string;
}

interface HotSearchResult {
  hots?: HotSearchItem[];
}

interface HotSearchResponse {
  code?: number;
  result?: HotSearchResult;
}

function buildParams(params: Map<string, string>): string {
  const parts: string[] = [];
  params.forEach((value: string, key: string) => {
    parts.push(encodeURIComponent(key) + '=' + encodeURIComponent(value));
  });
  return parts.join('&');
}

async function requestText(method: string, path: string, params: Map<string, string>): Promise<string> {
  const req: http.HttpRequest = http.createHttp();
  const headers: Record<string, string> = {
    'User-Agent': USER_AGENT,
    'Referer': 'https://music.163.com',
    'Accept': '*/*',
    'Accept-Language': 'zh-CN,zh-Hans;q=0.9'
  };
  const cookie: string = AppStore.getCookie();
  if (cookie.length > 0) {
    headers['Cookie'] = cookie;
  }
  let url: string = path.startsWith('http') ? path : BASE_URL + path;
  let body: string = '';
  if (method === 'GET') {
    const query: string = buildParams(params);
    if (query.length > 0) {
      url = url + '?' + query;
    }
  } else {
    headers['Content-Type'] = 'application/x-www-form-urlencoded';
    body = buildParams(params);
  }
  try {
    const resp: http.HttpResponse = await req.request(url, {
      method: method === 'GET' ? http.RequestMethod.GET : http.RequestMethod.POST,
      header: headers,
      extraData: body,
      expectDataType: http.HttpDataType.STRING,
      connectTimeout: 15000,
      readTimeout: 20000
    });
    const code: number = resp.responseCode as number;
    if (code !== 200) {
      throw new Error('HTTP ' + code.toString());
    }
    return resp.result as string;
  } finally {
    req.destroy();
  }
}

function firstArtistId(song: RawSong): string {
  const artists: RawArtist[] | undefined = song.ar !== undefined ? song.ar : song.artists;
  if (artists === undefined || artists.length === 0) {
    return '';
  }
  const id: number | undefined = artists[0].id;
  return id !== undefined ? id.toString() : '';
}

function joinArtistNames(song: RawSong): string {
  const artists: RawArtist[] | undefined = song.ar !== undefined ? song.ar : song.artists;
  if (artists === undefined) {
    return '';
  }
  const names: string[] = [];
  for (let i = 0; i < artists.length; i++) {
    const name: string | undefined = artists[i].name;
    if (name !== undefined && name.length > 0) {
      names.push(name);
    }
  }
  return names.join(' / ');
}

function mapSong(raw: RawSong): Song {
  const album: RawAlbum | undefined = raw.al !== undefined ? raw.al : raw.album;
  const albumId: number | undefined = album !== undefined ? album.id : undefined;
  const albumName: string | undefined = album !== undefined ? album.name : undefined;
  const cover: string | undefined = album !== undefined ? album.picUrl : undefined;
  const duration: number | undefined = raw.dt !== undefined ? raw.dt : raw.duration;
  const fee: number = raw.fee !== undefined ? raw.fee : 0;
  const id: number | undefined = raw.id;
  const name: string | undefined = raw.name;
  return {
    id: id !== undefined ? id.toString() : '',
    name: name !== undefined ? name : '',
    artist: joinArtistNames(raw),
    artistId: firstArtistId(raw),
    albumId: albumId !== undefined ? albumId.toString() : '',
    albumName: albumName !== undefined ? albumName : '',
    cover: cover !== undefined ? cover : '',
    durationMs: duration !== undefined ? duration : 0,
    vip: fee === 1 || fee === 4,
    source: 'netease'
  };
}

function mapPlaylist(raw: RawPlaylistBase): Playlist {
  const id: number | undefined = raw.id;
  const name: string | undefined = raw.name;
  const picUrl: string | undefined = raw.picUrl;
  const coverImgUrl: string | undefined = raw.coverImgUrl;
  const cover: string | undefined = picUrl !== undefined ? picUrl : coverImgUrl;
  const intro: string | undefined = raw.copywriter !== undefined ? raw.copywriter : raw.description;
  const creator: RawCreator | undefined = raw.creator;
  const playCount: number = raw.playCount !== undefined ? raw.playCount : 0;
  const trackCount: number = raw.trackCount !== undefined ? raw.trackCount : 0;
  return {
    id: id !== undefined ? id.toString() : '',
    name: name !== undefined ? name : '',
    cover: cover !== undefined ? cover : '',
    intro: intro !== undefined ? intro : '',
    author: creator !== undefined && creator.nickname !== undefined ? creator.nickname : '',
    playCount: playCount,
    songCount: trackCount,
    special: raw.specialType === 5
  };
}

function parseSearchPage(text: string, page: number, pageSize: number): SearchPage {
  const resp: CloudSearchResponse = JSON.parse(text) as CloudSearchResponse;
  const result: CloudSearchResult | undefined = resp.result;
  const rawSongs: RawSong[] = result !== undefined && result.songs !== undefined ? result.songs : [];
  const songs: Song[] = rawSongs.map((raw: RawSong): Song => mapSong(raw));
  const total: number = result !== undefined && result.songCount !== undefined ? result.songCount : songs.length;
  return {
    songs: songs,
    total: total,
    hasMore: page * pageSize < total
  };
}

async function fetchSongDetails(ids: string[]): Promise<Song[]> {
  const cParts: string[] = [];
  for (let i = 0; i < ids.length; i++) {
    cParts.push('{"id":' + ids[i] + '}');
  }
  const params: Map<string, string> = new Map<string, string>();
  params.set('c', '[' + cParts.join(',') + ']');
  params.set('ids', '[' + ids.join(',') + ']');
  const text: string = await requestText('GET', '/api/v3/song/detail', params);
  const resp: SongDetailResponse = JSON.parse(text) as SongDetailResponse;
  const rawSongs: RawSong[] = resp.songs !== undefined ? resp.songs : [];
  return rawSongs.map((raw: RawSong): Song => mapSong(raw));
}

export class NeteaseApi {
  static async searchSongs(keyword: string, page: number, pageSize: number = 30): Promise<SearchPage> {
    const params: Map<string, string> = new Map<string, string>();
    params.set('s', keyword);
    params.set('type', '1');
    params.set('offset', ((page - 1) * pageSize).toString());
    params.set('limit', pageSize.toString());
    const text: string = await requestText('GET', '/api/cloudsearch/pc', params);
    return parseSearchPage(text, page, pageSize);
  }

  static async recommendedPlaylists(limit: number = 12): Promise<Playlist[]> {
    const params: Map<string, string> = new Map<string, string>();
    params.set('limit', limit.toString());
    const text: string = await requestText('GET', '/api/personalized/playlist', params);
    const resp: PersonalizedPlaylistResponse = JSON.parse(text) as PersonalizedPlaylistResponse;
    const rawList: RawPlaylistBase[] = resp.result !== undefined ? resp.result : [];
    return rawList.map((raw: RawPlaylistBase): Playlist => mapPlaylist(raw));
  }

  static async newSongs(limit: number = 12): Promise<Song[]> {
    const params: Map<string, string> = new Map<string, string>();
    params.set('type', 'recommend');
    params.set('limit', limit.toString());
    const text: string = await requestText('GET', '/api/personalized/newsong', params);
    const resp: NewsongResponse = JSON.parse(text) as NewsongResponse;
    const items: NewsongItem[] = resp.result !== undefined ? resp.result : [];
    const songs: Song[] = [];
    for (let i = 0; i < items.length; i++) {
      const raw: RawSong | undefined = items[i].song;
      if (raw !== undefined) {
        songs.push(mapSong(raw));
      }
    }
    return songs;
  }

  static async hotSearch(): Promise<string[]> {
    const params: Map<string, string> = new Map<string, string>();
    params.set('type', '1111');
    const text: string = await requestText('POST', '/api/search/hot', params);
    const resp: HotSearchResponse = JSON.parse(text) as HotSearchResponse;
    const result: HotSearchResult | undefined = resp.result;
    const items: HotSearchItem[] = result !== undefined && result.hots !== undefined ? result.hots : [];
    const words: string[] = [];
    for (let i = 0; i < items.length; i++) {
      const word: string | undefined = items[i].first;
      if (word !== undefined && word.length > 0) {
        words.push(word);
      }
    }
    return words;
  }

  static async playlistWithSongs(playlistId: string, limit: number = MAX_PLAYLIST_TRACKS): Promise<PlaylistWithSongs> {
    const params: Map<string, string> = new Map<string, string>();
    params.set('id', playlistId);
    params.set('n', '100000');
    params.set('s', '8');
    const text: string = await requestText('POST', '/api/v6/playlist/detail', params);
    const resp: PlaylistDetailResponse = JSON.parse(text) as PlaylistDetailResponse;
    const detail: RawPlaylistDetail | undefined = resp.playlist;
    if (detail === undefined) {
      throw new Error('歌单不存在或已下架');
    }
    const playlist: Playlist = mapPlaylist(detail);
    const maxTracks: number = limit > 0 ? Math.min(limit, MAX_PLAYLIST_TRACKS) : MAX_PLAYLIST_TRACKS;
    const ids: string[] = [];
    if (detail.trackIds !== undefined) {
      for (let i = 0; i < detail.trackIds.length; i++) {
        const trackId: number | undefined = detail.trackIds[i].id;
        if (trackId !== undefined) {
          ids.push(trackId.toString());
        }
      }
    }
    let songs: Song[] = [];
    if (detail.tracks !== undefined && detail.tracks.length > 0 && detail.tracks.length >= ids.length) {
      songs = detail.tracks.slice(0, maxTracks).map((raw: RawSong): Song => mapSong(raw));
    } else if (ids.length > 0) {
      const cappedIds: string[] = ids.slice(0, maxTracks);
      const songMap: Map<string, Song> = new Map<string, Song>();
      for (let start = 0; start < cappedIds.length; start += DETAIL_CHUNK_SIZE) {
        const chunk: string[] = cappedIds.slice(start, start + DETAIL_CHUNK_SIZE);
        const details: Song[] = await fetchSongDetails(chunk);
        for (let i = 0; i < details.length; i++) {
          songMap.set(details[i].id, details[i]);
        }
      }
      for (let i = 0; i < cappedIds.length; i++) {
        const song: Song | undefined = songMap.get(cappedIds[i]);
        if (song !== undefined) {
          songs.push(song);
        }
      }
    } else if (detail.tracks !== undefined) {
      songs = detail.tracks.slice(0, maxTracks).map((raw: RawSong): Song => mapSong(raw));
    }
    return { playlist: playlist, songs: songs.slice(0, maxTracks) };
  }

  static async songUrl(songId: string): Promise<ResolveResult> {
    const params: Map<string, string> = new Map<string, string>();
    params.set('id', songId);
    params.set('ids', '[' + songId + ']');
    params.set('br', AppStore.qualityBr().toString());
    let text: string = '';
    try {
      text = await requestText('GET', '/api/song/enhance/player/url', params);
    } catch (err) {
      return { url: '', error: '获取播放链接失败，请检查网络' };
    }
    const resp: SongUrlResponse = JSON.parse(text) as SongUrlResponse;
    const data: SongUrlItem[] = resp.data !== undefined ? resp.data : [];
    if (data.length === 0) {
      return { url: '', error: '获取播放链接失败' };
    }
    const first: SongUrlItem = data[0];
    let url: string = '';
    if (first.url !== undefined && first.url !== null) {
      url = first.url;
    }
    if (url.length === 0) {
      return { url: '', error: '这首歌曲暂无版权或需要会员' };
    }
    if (first.freeTrialInfo !== undefined && first.freeTrialInfo !== null) {
      return { url: '', error: '当前仅能获取试听片段，请导入会员 Cookie 后再试' };
    }
    if (url.startsWith('http://')) {
      url = 'https://' + url.substring(7);
    }
    return { url: url, error: '' };
  }

  static async lyric(songId: string): Promise<LyricLine[]> {
    const params: Map<string, string> = new Map<string, string>();
    params.set('id', songId);
    params.set('lv', '1');
    params.set('kv', '1');
    params.set('tv', '-1');
    let text: string = '';
    try {
      text = await requestText('GET', '/api/song/lyric', params);
    } catch (err) {
      return [];
    }
    const resp: LyricResponse = JSON.parse(text) as LyricResponse;
    const lrc: string = resp.lrc !== undefined && resp.lrc.lyric !== undefined ? resp.lrc.lyric : '';
    if (lrc.length === 0) {
      return [];
    }
    let lines: LyricLine[] = parseLrc(lrc);
    const translationText: string =
      resp.tlyric !== undefined && resp.tlyric.lyric !== undefined ? resp.tlyric.lyric : '';
    if (translationText.length > 0) {
      const translation: LyricLine[] = parseLrc(translationText);
      lines = mergeTranslation(lines, translation);
    }
    return lines;
  }

  static async userInfo(): Promise<UserInfo | null> {
    let text: string = '';
    try {
      text = await requestText('GET', '/api/w/nuser/account/get', new Map<string, string>());
    } catch (err) {
      return null;
    }
    const resp: AccountResponse = JSON.parse(text) as AccountResponse;
    const profile: RawProfile | undefined | null = resp.profile;
    if (profile === undefined || profile === null) {
      return null;
    }
    const userId: number | undefined = profile.userId;
    const nickname: string | undefined = profile.nickname;
    const avatar: string | undefined = profile.avatarUrl;
    return {
      userId: userId !== undefined ? userId.toString() : '',
      nickname: nickname !== undefined ? nickname : '',
      avatar: avatar !== undefined ? avatar : ''
    };
  }

  static async userPlaylists(userId: string): Promise<Playlist[]> {
    const params: Map<string, string> = new Map<string, string>();
    params.set('uid', userId);
    params.set('offset', '0');
    params.set('limit', '100');
    params.set('includeVideo', 'true');
    const text: string = await requestText('POST', '/api/user/playlist', params);
    const resp: UserPlaylistResponse = JSON.parse(text) as UserPlaylistResponse;
    const rawList: RawPlaylistBase[] = resp.playlist !== undefined ? resp.playlist : [];
    return rawList.map((raw: RawPlaylistBase): Playlist => mapPlaylist(raw));
  }
}
