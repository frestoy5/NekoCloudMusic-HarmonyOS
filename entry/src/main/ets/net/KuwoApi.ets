import { requestText, cookieValue, decodeHtml, toHttps } from './Http';
import { AppStore } from '../store/AppStore';
import { Playlist, ResolveResult, SearchPage, Song } from '../model/Models';
import { SOURCE_KUWO } from '../model/Source';

const KUWO_UA: string =
  'Mozilla/5.0 (Linux; Android 14) AppleWebKit/537.36 Chrome/120 Mobile Safari/537.36';
const COVER_BASE: string = 'https://img4.kuwo.cn/star/albumcover/500/';
const PC_API: string = 'http://nplserver.kuwo.cn/pl.svc';
const PC_PROD: string = 'MUSIC_9.6.0.0_UG1';

interface KuwoTrack {
  DC_TARGETID?: string;
  SONGNAME?: string;
  NAME?: string;
  ARTIST?: string;
  ALBUM?: string;
  ALBUMID?: string;
  DURATION?: number | string;
  web_albumpic_short?: string;
  musicrid?: string;
  MUSICRID?: string;
  rid?: string;
  id?: string;
  name?: string;
  artist?: string;
  album?: string;
  albumid?: string;
  albumId?: string;
  pic?: string;
  pic120?: string;
  albumpic?: string;
  artistid?: string;
  falbum?: string;
  duration?: number | string;
}

interface KuwoTrackList {
  abslist?: KuwoTrack[];
  TOTAL?: string | number;
}

interface KuwoPlaylistRaw {
  id?: string | number;
  playlistid?: string | number;
  DC_TARGETID?: string | number;
  title?: string;
  name?: string;
  pic?: string;
  img?: string;
  hts_pic?: string;
  info?: string;
  intro?: string;
  nickname?: string;
  userName?: string;
  playcnt?: number;
  listencnt?: number;
  songnum?: number;
  musicnum?: number;
  total?: number;
  musicList?: KuwoTrack[];
  musiclist?: KuwoTrack[];
}

interface KuwoWebData extends KuwoPlaylistRaw {
  list?: KuwoPlaylistRaw[];
}

interface KuwoWebResponse {
  code?: number;
  msg?: string;
  data?: KuwoWebData;
}

interface KuwoPcResponse {
  errcode?: number;
  reason?: string;
  plist?: KuwoPlaylistRaw[];
  info?: KuwoPlaylistRaw;
}

interface KuwoUrlData {
  url?: string;
  format?: string;
  bitrate?: number;
}

interface KuwoUrlResponse {
  code?: number;
  msg?: string;
  data?: KuwoUrlData;
}

interface KuwoUserPlaylists {
  likes: Playlist | null;
  playlists: Playlist[];
}

function headers(cookie: string): Record<string, string> {
  const result: Record<string, string> = {
    'User-Agent': KUWO_UA,
    'Referer': 'https://www.kuwo.cn/',
    'Accept': 'application/json, text/plain, */*'
  };
  if (cookie.length > 0) {
    result['Cookie'] = cookie;
    const token: string = cookieValue(cookie, 'kw_token');
    if (token.length > 0) {
      result['csrf'] = token;
    }
  }
  return result;
}

function clean(value: string): string {
  return decodeHtml(value);
}

function coverUrl(value: string): string {
  if (value.length === 0) {
    return '';
  }
  if (value.startsWith('http')) {
    return toHttps(value);
  }
  const slash: number = value.indexOf('/');
  return slash < 0 ? '' : COVER_BASE + value.substring(slash + 1);
}

function firstNonEmpty(values: string[]): string {
  for (let i = 0; i < values.length; i++) {
    if (values[i].length > 0) {
      return values[i];
    }
  }
  return '';
}

function numberText(value: number | string | undefined): string {
  if (value === undefined) {
    return '';
  }
  if (typeof value === 'number') {
    return value.toString();
  }
  return value.trim();
}

function numberValue(value: number | string | undefined, fallback: number): number {
  if (value === undefined) {
    return fallback;
  }
  if (typeof value === 'number') {
    return value;
  }
  const parsed: number = Number.parseInt(value, 10);
  return Number.isNaN(parsed) ? fallback : parsed;
}

function normalizeDuration(value: number): number {
  if (value <= 0) {
    return 0;
  }
  return value < 10000 ? Math.floor(value * 1000) : Math.floor(value);
}

function parseDurationMs(track: KuwoTrack): number {
  let raw: number | string | undefined = track.duration !== undefined ? track.duration : track.DURATION;
  if (raw === undefined) {
    return 0;
  }
  if (typeof raw === 'number') {
    return normalizeDuration(raw);
  }
  const text: string = raw.trim();
  if (text.indexOf(':') >= 0) {
    let total: number = 0;
    const parts: string[] = text.split(':');
    for (let i = 0; i < parts.length; i++) {
      const parsed: number = Number.parseInt(parts[i].trim(), 10);
      total = total * 60 + (Number.isNaN(parsed) ? 0 : parsed);
    }
    return total * 1000;
  }
  const value: number = Number.parseFloat(text);
  return Number.isNaN(value) ? 0 : normalizeDuration(value);
}

function mapSong(o: KuwoTrack): Song | null {
  let rawId: string = firstNonEmpty([
    o.musicrid !== undefined ? o.musicrid : '',
    o.MUSICRID !== undefined ? o.MUSICRID : '',
    o.rid !== undefined ? o.rid : '',
    o.id !== undefined ? o.id : ''
  ]);
  if (rawId.startsWith('MUSIC_')) {
    rawId = rawId.substring(6);
  }
  const rid: string = rawId.trim();
  if (rid.length === 0) {
    return null;
  }
  const name: string = clean(firstNonEmpty([
    o.name !== undefined ? o.name : '',
    o.SONGNAME !== undefined ? o.SONGNAME : '',
    o.NAME !== undefined ? o.NAME : ''
  ]));
  if (name.length === 0) {
    return null;
  }
  const artist: string = clean(firstNonEmpty([
    o.artist !== undefined ? o.artist : '',
    o.ARTIST !== undefined ? o.ARTIST : ''
  ]));
  const album: string = clean(firstNonEmpty([
    o.album !== undefined ? o.album : '',
    o.ALBUM !== undefined ? o.ALBUM : '',
    o.falbum !== undefined ? o.falbum : ''
  ]));
  const albumId: string = firstNonEmpty([
    o.albumid !== undefined ? o.albumid : '',
    o.ALBUMID !== undefined ? o.ALBUMID : '',
    o.albumId !== undefined ? o.albumId : ''
  ]);
  const cover: string = coverUrl(firstNonEmpty([
    o.web_albumpic_short !== undefined ? o.web_albumpic_short : '',
    o.pic !== undefined ? o.pic : '',
    o.pic120 !== undefined ? o.pic120 : '',
    o.albumpic !== undefined ? o.albumpic : ''
  ]));
  const artistId: string = o.artistid !== undefined ? o.artistid : '';
  return {
    id: rid,
    name: name,
    artist: artist,
    artistId: artistId === '0' ? '' : artistId,
    albumId: albumId === '0' ? '' : albumId,
    albumName: album,
    cover: cover,
    durationMs: parseDurationMs(o),
    vip: false,
    source: SOURCE_KUWO,
    playId: rid
  };
}

function mapPlaylist(o: KuwoPlaylistRaw): Playlist | null {
  const id: string = firstNonEmpty([
    numberText(o.id),
    numberText(o.playlistid),
    numberText(o.DC_TARGETID)
  ]).trim();
  if (id.length === 0 || id === '0') {
    return null;
  }
  const name: string = clean(firstNonEmpty([
    o.title !== undefined ? o.title : '',
    o.name !== undefined ? o.name : ''
  ]));
  if (name.length === 0) {
    return null;
  }
  const cover: string = coverUrl(firstNonEmpty([
    o.pic !== undefined ? o.pic : '',
    o.img !== undefined ? o.img : '',
    o.hts_pic !== undefined ? o.hts_pic : ''
  ]));
  return {
    id: id,
    name: name,
    cover: cover,
    intro: clean(firstNonEmpty([
      o.info !== undefined ? o.info : '',
      o.intro !== undefined ? o.intro : ''
    ])),
    author: clean(firstNonEmpty([
      o.nickname !== undefined ? o.nickname : '',
      o.userName !== undefined ? o.userName : ''
    ])),
    playCount: o.playcnt !== undefined ? o.playcnt : (o.listencnt !== undefined ? o.listencnt : 0),
    songCount: o.songnum !== undefined ? o.songnum :
      (o.musicnum !== undefined ? o.musicnum : (o.total !== undefined ? o.total : 0)),
    special: false,
    source: SOURCE_KUWO
  };
}

function isLikesName(name: string): boolean {
  return name.indexOf('我喜欢') >= 0 || name.indexOf('我喜欢的音乐') >= 0 ||
    name === '喜欢的音乐' || name === '我的喜欢' || name === '我的收藏' ||
    name.indexOf('我喜欢听') >= 0;
}

function mapTracks(list: KuwoTrack[] | undefined): Song[] {
  const out: Song[] = [];
  if (list === undefined) {
    return out;
  }
  for (let i = 0; i < list.length; i++) {
    const song: Song | null = mapSong(list[i]);
    if (song !== null) {
      out.push(song);
    }
  }
  return out;
}

export class KuwoApi {
  static cookie(): string {
    return AppStore.getSourceCookie(SOURCE_KUWO);
  }

  static isLoggedIn(): boolean {
    const cookie: string = KuwoApi.cookie();
    const uid: string = cookieValue(cookie, 'userid');
    const sid: string = cookieValue(cookie, 'sid');
    const webSid: string = cookieValue(cookie, 'websid');
    return uid.trim().length > 0 && (sid.length > 0 || webSid.length > 0);
  }

  private static async getJson(url: string): Promise<string> {
    return requestText(url, 'GET', { headers: headers(KuwoApi.cookie()) });
  }

  /** 酷我 PC 云同步协议：uid/sid 来自网页登录保存的 Cookie。 */
  private static async pcCall(op: string, extra: string = ''): Promise<KuwoPcResponse> {
    const cookie: string = KuwoApi.cookie();
    const uid: string = cookieValue(cookie, 'userid');
    const sid: string = cookieValue(cookie, 'sid');
    const webSid: string = cookieValue(cookie, 'websid');
    if (uid.trim().length === 0 || (sid.length === 0 && webSid.length === 0)) {
      throw new Error('酷我音乐未登录');
    }
    const sids: string[] = sid.length > 0 ? [sid] : [];
    if (webSid.length > 0 && webSid !== sid) {
      sids.push(webSid);
    }
    let lastError: Error = new Error('酷我音乐请求失败');
    for (let i = 0; i < sids.length; i++) {
      const url: string = PC_API + '?op=' + encodeURIComponent(op) +
        '&encode=utf-8&plat=pc&corp=kuwo' +
        '&uid=' + encodeURIComponent(uid) + '&sid=' + encodeURIComponent(sids[i]) +
        '&devid=0&prod=' + PC_PROD +
        '&ttime=' + Math.floor(Date.now() / 1000).toString() + '&source=pc' + extra;
      try {
        const text: string = await KuwoApi.getJson(url);
        const root: KuwoPcResponse = JSON.parse(text) as KuwoPcResponse;
        const code: number = root.errcode !== undefined ? root.errcode : 0;
        if (code !== 0) {
          throw new Error('酷我音乐 ' + (root.reason !== undefined ? root.reason : '') +
            '（' + code.toString() + '）');
        }
        return root;
      } catch (err) {
        lastError = err as Error;
      }
    }
    throw lastError;
  }

  /** 酷我网页 wapi 请求。 */
  private static async webCall(path: string, query: string): Promise<KuwoWebResponse> {
    const url: string = 'https://wapi.kuwo.cn/api/www/' + path + '?' + query +
      '&httpsStatus=1&reqId=' + KuwoApi.reqId() + '&plat=web_www&from=';
    const text: string = await KuwoApi.getJson(url);
    const root: KuwoWebResponse = JSON.parse(text) as KuwoWebResponse;
    const code: number = root.code !== undefined ? root.code : 200;
    if (code !== 200) {
      throw new Error('酷我音乐 ' + (root.msg !== undefined ? root.msg : '') + '（' + code.toString() + '）');
    }
    return root;
  }

  private static reqId(): string {
    return Math.floor(Math.random() * 0xFFFFFFFF).toString(16) + '-' +
      Date.now().toString(16);
  }

  static async searchSongs(keyword: string, page: number = 1, pageSize: number = 30): Promise<SearchPage> {
    const n: number = Math.min(Math.max(pageSize, 1), 50);
    const p: number = Math.max(page, 1);
    const url: string = 'https://search.kuwo.cn/r.s?client=kt&cluster=0&strategy=2012&ver=mbox' +
      '&encoding=utf8&rformat=json&mobi=1&vipver=1&ft=music&newver=1' +
      '&vermerge=1&show_copyright_off=1&issubtitle=1&correct=1' +
      '&pn=' + (p - 1).toString() + '&rn=' + n.toString() +
      '&all=' + encodeURIComponent(keyword);
    const text: string = await KuwoApi.getJson(url);
    const root: KuwoTrackList = JSON.parse(text) as KuwoTrackList;
    const list: KuwoTrack[] = root.abslist !== undefined ? root.abslist : [];
    const out: Song[] = [];
    for (let i = 0; i < list.length; i++) {
      const item: KuwoTrack = list[i];
      const rid: string = item.DC_TARGETID !== undefined ? item.DC_TARGETID.trim() : '';
      if (rid.length === 0) {
        continue;
      }
      const song: Song | null = mapSong(item);
      if (song !== null) {
        out.push(song);
      }
    }
    const total: number = numberValue(root.TOTAL, out.length);
    return { songs: out, total: total, hasMore: p * n < total };
  }

  static async recommendedPlaylists(limit: number = 12): Promise<Playlist[]> {
    const cookie: string = KuwoApi.cookie();
    const uid: string = cookieValue(cookie, 'userid');
    const sid: string = cookieValue(cookie, 'sid');
    const webSid: string = sid.length > 0 ? sid : cookieValue(cookie, 'websid');
    try {
      const root: KuwoWebResponse = await KuwoApi.webCall(
        'rcm/index/playlist',
        'loginUid=' + encodeURIComponent(uid.length > 0 ? uid : '0') +
          '&loginSid=' + encodeURIComponent(webSid)
      );
      const data: KuwoWebData | undefined = root.data;
      if (data === undefined || data.list === undefined) {
        return [];
      }
      const out: Playlist[] = [];
      for (let i = 0; i < data.list.length; i++) {
        const item: Playlist | null = mapPlaylist(data.list[i]);
        if (item !== null) {
          out.push(item);
        }
      }
      return out.slice(0, Math.max(limit, 0));
    } catch (err) {
      return [];
    }
  }

  static async playlistDetail(id: string): Promise<Playlist | null> {
    if (id.trim().length === 0) {
      return null;
    }
    try {
      const root: KuwoWebResponse = await KuwoApi.webCall(
        'playlist/playListInfo',
        'pid=' + encodeURIComponent(id) + '&pn=1&rn=1'
      );
      const data: KuwoWebData | undefined = root.data;
      if (data !== undefined) {
        const mapped: Playlist | null = mapPlaylist(data);
        if (mapped !== null) {
          mapped.songCount = data.total !== undefined ? data.total :
            (data.musicList !== undefined ? data.musicList.length : mapped.songCount);
          return mapped;
        }
      }
    } catch (err) {
      // 回退 PC 协议
    }
    try {
      const root: KuwoPcResponse = await KuwoApi.pcCall('pl3_getlist', '&pid=' + encodeURIComponent(id) + '&sig=0');
      const info: KuwoPlaylistRaw | undefined = root.info;
      if (info === undefined) {
        return null;
      }
      const mapped: Playlist | null = mapPlaylist(info);
      if (mapped !== null) {
        mapped.id = mapped.id.length > 0 ? mapped.id : id;
        return mapped;
      }
    } catch (err) {
      return null;
    }
    return null;
  }

  static async playlistTracks(id: string, page: number = 1, pageSize: number = 100): Promise<SearchPage> {
    const p: number = Math.max(page, 1);
    const n: number = Math.min(Math.max(pageSize, 1), 100);
    if (id.trim().length === 0) {
      return { songs: [], total: 0, hasMore: false };
    }
    try {
      const root: KuwoWebResponse = await KuwoApi.webCall(
        'playlist/playListInfo',
        'pid=' + encodeURIComponent(id) + '&pn=' + p.toString() + '&rn=' + n.toString()
      );
      const data: KuwoWebData | undefined = root.data;
      if (data !== undefined) {
        const songs: Song[] = mapTracks(data.musicList);
        const total: number = data.total !== undefined ? data.total : songs.length;
        if (songs.length > 0 || total > 0 || p > 1) {
          return { songs: songs, total: total, hasMore: p * n < total };
        }
      }
    } catch (err) {
      // 回退 PC 协议
    }
    if (p > 1) {
      return { songs: [], total: 0, hasMore: false };
    }
    try {
      const root: KuwoPcResponse = await KuwoApi.pcCall('pl3_getlist', '&pid=' + encodeURIComponent(id) + '&sig=0');
      const info: KuwoPlaylistRaw | undefined = root.info;
      if (info === undefined) {
        return { songs: [], total: 0, hasMore: false };
      }
      const songs: Song[] = mapTracks(info.musiclist);
      return { songs: songs, total: songs.length, hasMore: false };
    } catch (err) {
      return { songs: [], total: 0, hasMore: false };
    }
  }

  static async userPlaylists(): Promise<Playlist[]> {
    if (!KuwoApi.isLoggedIn()) {
      return [];
    }
    try {
      const root: KuwoPcResponse = await KuwoApi.pcCall('pl3_getuserlists');
      const list: KuwoPlaylistRaw[] = root.plist !== undefined ? root.plist : [];
      const out: Playlist[] = [];
      for (let i = 0; i < list.length; i++) {
        const item: Playlist | null = mapPlaylist(list[i]);
        if (item !== null) {
          out.push(item);
        }
      }
      return out;
    } catch (err) {
      return [];
    }
  }

  static async likesPlaylist(): Promise<Playlist | null> {
    const lists: Playlist[] = await KuwoApi.userPlaylists();
    for (let i = 0; i < lists.length; i++) {
      if (isLikesName(lists[i].name)) {
        return lists[i];
      }
    }
    return null;
  }

  static async songUrl(song: Song): Promise<ResolveResult> {
    if (song.id.trim().length === 0) {
      return { url: '', error: '酷我音乐歌曲 ID 为空', source: SOURCE_KUWO };
    }
    const quality: string = AppStore.getSourceQuality(SOURCE_KUWO);
    let br: string = '';
    if (quality === '128') {
      br = '128kmp3';
    } else if (quality === '320') {
      br = '320kmp3';
    } else if (quality === 'lossless') {
      br = '2000kflac';
    }
    const defaultUrl: string = 'https://wapi.kuwo.cn/api/v1/www/music/playUrl' +
      '?type=music&httpsStatus=1&plat=web_www&mid=' + encodeURIComponent(song.id);
    const qualityUrl: string = br.length === 0 ? defaultUrl :
      'https://mobi.kuwo.cn/mobi.s?f=web&source=kwplayer_ar_1.1.9_oppo_118980_320.apk' +
        '&type=convert_url_with_sign&rid=' + encodeURIComponent(song.id) + '&br=' + br;
    let root: KuwoUrlResponse | null = await KuwoApi.fetchUrl(qualityUrl);
    if (root === null) {
      return { url: '', error: '酷我音乐请求失败', source: SOURCE_KUWO };
    }
    let data: KuwoUrlData | undefined = root.data;
    let url: string = data !== undefined && data.url !== undefined ? data.url : '';
    if (br.length > 0 && (url.length === 0 ||
      (quality === 'lossless' && (data === undefined || data.format === undefined ||
        data.format.toLowerCase() !== 'flac')))) {
      const fallback: KuwoUrlResponse | null = await KuwoApi.fetchUrl(defaultUrl);
      if (fallback !== null && fallback.data !== undefined && fallback.data.url !== undefined &&
        fallback.data.url.length > 0) {
        data = fallback.data;
        url = fallback.data.url;
      }
    }
    if (url.length === 0) {
      const message: string = root.msg !== undefined && root.msg.length > 0 ? root.msg : '酷我音乐未返回可播放地址';
      return { url: '', error: message, source: SOURCE_KUWO };
    }
    return { url: toHttps(url), error: '', source: SOURCE_KUWO };
  }

  private static async fetchUrl(url: string): Promise<KuwoUrlResponse | null> {
    try {
      const text: string = await KuwoApi.getJson(url);
      return JSON.parse(text) as KuwoUrlResponse;
    } catch (err) {
      return null;
    }
  }
}
