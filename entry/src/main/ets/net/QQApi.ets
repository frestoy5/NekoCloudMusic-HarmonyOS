import { util } from '@kit.ArkTS';
import { requestText, cookieValue, decodeHtml, stripJsonp, toHttps } from './Http';
import { AppStore } from '../store/AppStore';
import { LyricLine, Playlist, ResolveResult, SearchPage, Song } from '../model/Models';
import { mergeTranslation, parseLrc } from '../util/Lrc';
import { SOURCE_QQ } from '../model/Source';

const QQ_UA: string =
  'Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36 (KHTML, like Gecko) ' +
  'Chrome/120 Mobile Safari/537.36';
const SEARCH_HOST: string = 'shc.y.qq.com';
const FALLBACK_SEARCH_HOST: string = 'c.y.qq.com';
const PLAYLIST_TTL_MS: number = 2 * 60 * 1000;

interface QQSinger {
  name?: string;
}

interface QQAlbumBrief {
  mid?: string;
  name?: string;
}

interface QQPay {
  payplay?: number;
}

interface QQSongRaw {
  songmid?: string;
  mid?: string;
  songname?: string;
  name?: string;
  albummid?: string;
  album?: QQAlbumBrief;
  albumname?: string;
  singer?: QQSinger[];
  interval?: number;
  pay?: QQPay;
  payplay?: number;
  strMediaMid?: string;
  media_mid?: string;
  songid?: string | number;
  songId?: string | number;
  file?: QQAlbumBrief;
}

interface QQDissRaw {
  dissid?: string | number;
  dissname?: string;
  imgurl?: string;
  logo?: string;
  creator?: QQSinger;
  listennum?: number;
  song_count?: number;
  songnum?: number;
}

interface QQSearchSong {
  list?: QQSongRaw[];
  totalnum?: number;
}

interface QQSearchEnvelope {
  song?: QQSearchSong;
}

interface QQSearchData {
  data?: QQSearchEnvelope;
}

interface QQMusicuSong {
  list?: QQSongRaw[];
  totalnum?: number;
}

interface QQMusicuInner {
  song?: QQMusicuSong;
}

interface QQMusicuData {
  body?: QQMusicuInner;
}

interface QQMusicuBody {
  code?: number;
  data?: QQMusicuData;
}

interface QQMusicuResponse {
  req?: QQMusicuBody;
  data?: QQMusicuBody;
}

interface QQComm {
  ct?: number;
  cv?: string | number;
  uin?: string;
  authst?: string;
  format?: string;
  tmeLoginType?: number;
}

interface QQSearchParam {
  query: string;
  grp: number;
  num_per_page: number;
  page_num: number;
  search_type: number;
}

interface QQSearchReq {
  module: string;
  method: string;
  param: QQSearchParam;
}

interface QQSearchBody {
  comm: QQComm;
  req: QQSearchReq;
}

interface QQPurlParam {
  guid: string;
  songmid: string[];
  songtype: number[];
  uin: string;
  loginflag: number;
  platform: string;
  filename?: string[];
}

interface QQPurlReq {
  module: string;
  method: string;
  param: QQPurlParam;
}

interface QQPurlBody {
  req_0: QQPurlReq;
  comm: QQComm;
}

interface QQPurlInfo {
  purl?: string;
}

interface QQPurlData {
  midurlinfo?: QQPurlInfo[];
  sip?: string[];
}

interface QQPurlEnvelope {
  data?: QQPurlData;
}

interface QQPurlResponse {
  req_0?: QQPurlEnvelope;
}

interface QQPlaylistData {
  cdlist?: QQDissRaw[];
}

interface QQPlaylistInfo {
  dissname?: string;
  logo?: string;
  cover?: string;
  intro?: string;
  nickname?: string;
  visitnum?: number;
  songnum?: number;
  songlist?: QQSongRaw[];
}

interface QQPlaylistResponse {
  cdlist?: QQPlaylistInfo[];
}

interface QQRecommendData {
  list?: QQDissRaw[];
}

interface QQRecommendResponse {
  data?: QQRecommendData;
}

interface QQLyricParam {
  songMID: string;
  format: string;
}

interface QQLyricReq {
  module: string;
  method: string;
  param: QQLyricParam;
}

interface QQLyricBody {
  comm: QQComm;
  req: QQLyricReq;
}

interface QQLyricData {
  lyric?: string;
  trans?: string;
}

interface QQDissItem {
  tid?: string | number;
  diss_name?: string;
  diss_cover?: string;
  dirid?: number;
  listen_num?: number;
  listennum?: number;
  song_cnt?: number;
}

interface QQCreatedDissData {
  disslist?: QQDissItem[];
}

interface QQCreatedDiss {
  data?: QQCreatedDissData;
}

interface QQCollectedDiss {
  dissid?: string | number;
  dissname?: string;
  logo?: string;
  listennum?: number;
  songnum?: number;
}

interface QQCollectedData {
  cdlist?: QQCollectedDiss[];
}

interface QQCollectedResponse {
  data?: QQCollectedData;
}

interface QQLyricEnvelope {
  data?: QQLyricData;
}

interface QQLyricResponse {
  req?: QQLyricEnvelope;
}

function headers(cookie: string, referer: string = 'https://y.qq.com/'): Record<string, string> {
  const result: Record<string, string> = {
    'User-Agent': QQ_UA,
    'Referer': referer,
    'Accept': 'application/json, text/plain, */*'
  };
  if (cookie.length > 0) {
    result['Cookie'] = cookie;
  }
  return result;
}

function cookie(): string {
  return AppStore.getSourceCookie(SOURCE_QQ);
}

function uin(raw: string): string {
  const value: string = cookieValue(raw, 'uin').length > 0 ?
    cookieValue(raw, 'uin') : cookieValue(raw, 'wxuin');
  const digits: string = value.replace(/[^0-9]/g, '');
  return digits.length > 0 ? digits : '0';
}

function rawUin(raw: string): string {
  const first: string = cookieValue(raw, 'uin');
  const second: string = cookieValue(raw, 'wxuin');
  if (first.length > 0) {
    return first;
  }
  return second.length > 0 ? second : '0';
}

function musicKey(raw: string): string {
  const first: string = cookieValue(raw, 'qm_keyst');
  return first.length > 0 ? first : cookieValue(raw, 'qqmusic_key');
}

function musicuComm(raw: string): QQComm {
  const comm: QQComm = {
    ct: 19,
    cv: '1859',
    uin: raw.length === 0 ? '0' : rawUin(raw)
  };
  const auth: string = musicKey(raw);
  if (auth.length > 0) {
    comm.authst = auth;
  }
  return comm;
}

function albumCover(albumMid: string): string {
  return albumMid.length === 0 ? '' :
    'https://y.qq.com/music/photo_new/T002R800x800M000' + albumMid + '.jpg';
}

function artistNames(song: QQSongRaw): string {
  const singers: QQSinger[] | undefined = song.singer;
  if (singers === undefined) {
    return '';
  }
  const names: string[] = [];
  for (let i = 0; i < singers.length; i++) {
    const name: string | undefined = singers[i].name;
    if (name !== undefined && name.length > 0) {
      names.push(name);
    }
  }
  return names.join(' / ');
}

function mediaMid(song: QQSongRaw): string {
  const direct: string = song.strMediaMid !== undefined && song.strMediaMid.length > 0 ?
    song.strMediaMid : (song.media_mid !== undefined ? song.media_mid : '');
  if (direct.length > 0) {
    return direct;
  }
  if (song.file !== undefined && song.file.mid !== undefined) {
    return song.file.mid;
  }
  return '';
}

function parseSong(song: QQSongRaw): Song | null {
  const mid: string = song.songmid !== undefined && song.songmid.length > 0 ?
    song.songmid : (song.mid !== undefined ? song.mid : '');
  const rawName: string = song.songname !== undefined && song.songname.length > 0 ?
    song.songname : (song.name !== undefined ? song.name : '');
  const name: string = decodeHtml(rawName);
  if (mid.length === 0 || name.length === 0) {
    return null;
  }
  let albumMid: string = song.albummid !== undefined ? song.albummid : '';
  let albumName: string = song.albumname !== undefined ? song.albumname : '';
  if (song.album !== undefined) {
    if (albumMid.length === 0 && song.album.mid !== undefined) {
      albumMid = song.album.mid;
    }
    if (albumName.length === 0 && song.album.name !== undefined) {
      albumName = song.album.name;
    }
  }
  const payplay: number = song.pay !== undefined && song.pay.payplay !== undefined ? song.pay.payplay :
    (song.payplay !== undefined ? song.payplay : 0);
  const songIdValue: string | number | undefined = song.songid !== undefined ? song.songid :
    song.songId;
  const songId: string = songIdValue !== undefined ? songIdValue.toString() :
    (mediaMid(song).length > 0 ? mid : mid);
  return {
    id: mid,
    name: name,
    artist: artistNames(song),
    artistId: '',
    albumId: albumMid,
    albumName: decodeHtml(albumName),
    cover: albumCover(albumMid),
    durationMs: song.interval !== undefined ? song.interval * 1000 : 0,
    vip: payplay === 1,
    source: SOURCE_QQ,
    playId: mid,
    playSubId: mediaMid(song),
    sourceSongId: songId
  };
}

function parseSongs(list: QQSongRaw[] | undefined): Song[] {
  const out: Song[] = [];
  if (list === undefined) {
    return out;
  }
  for (let i = 0; i < list.length; i++) {
    const song: Song | null = parseSong(list[i]);
    if (song !== null) {
      out.push(song);
    }
  }
  return out;
}

function normalizePlaylist(diss: QQDissRaw): Playlist | null {
  const idValue: string | number | undefined = diss.dissid;
  if (idValue === undefined) {
    return null;
  }
  const id: string = idValue.toString().trim();
  if (id.length === 0) {
    return null;
  }
  const name: string = decodeHtml(diss.dissname !== undefined ? diss.dissname : '');
  return {
    id: id,
    name: name,
    cover: toHttps(diss.imgurl !== undefined ? diss.imgurl : (diss.logo !== undefined ? diss.logo : '')),
    intro: '',
    author: diss.creator !== undefined && diss.creator.name !== undefined ? diss.creator.name : '',
    playCount: diss.listennum !== undefined ? diss.listennum : 0,
    songCount: diss.song_count !== undefined ? diss.song_count :
      (diss.songnum !== undefined ? diss.songnum : 0),
    special: false,
    source: SOURCE_QQ
  };
}

function decodeBase64Text(value: string): string {
  if (value.length === 0) {
    return '';
  }
  try {
    const helper: util.Base64Helper = new util.Base64Helper();
    const bytes: Uint8Array = helper.decodeSync(value, util.Type.BASIC);
    const decoder: util.TextDecoder = util.TextDecoder.create('utf-8');
    return decoder.decodeToString(bytes);
  } catch (err) {
    return value;
  }
}

export class QQApi {
  private static playlistCache: Map<string, QQPlaylistInfo> = new Map<string, QQPlaylistInfo>();
  private static playlistCacheAt: number = 0;

  static isLoggedIn(): boolean {
    const raw: string = cookie();
    return uin(raw) !== '0' &&
      (cookieValue(raw, 'qm_keyst').length > 0 || cookieValue(raw, 'qqmusic_key').length > 0);
  }

  private static async getJson(url: string, withCookie: boolean = true): Promise<string> {
    const text: string = await requestText(url, 'GET', {
      headers: headers(withCookie ? cookie() : '')
    });
    return stripJsonp(text);
  }

  private static async postJson(url: string, body: string): Promise<string> {
    const requestHeaders: Record<string, string> = headers(cookie());
    requestHeaders['Content-Type'] = 'application/json; charset=utf-8';
    const text: string = await requestText(url, 'POST', {
      headers: requestHeaders,
      body: body
    });
    return stripJsonp(text);
  }

  private static async searchShc(host: string, keyword: string, page: number, pageSize: number): Promise<SearchPage | null> {
    const url: string = 'https://' + host + '/soso/fcgi-bin/search_for_qq_cp?format=json&p=' +
      page.toString() + '&n=' + pageSize.toString() + '&w=' + encodeURIComponent(keyword);
    const text: string = await QQApi.getJson(url);
    const root: QQSearchData = JSON.parse(text) as QQSearchData;
    if (root.data === undefined || root.data.song === undefined) {
      return null;
    }
    const song: QQSearchSong = root.data.song;
    const items: Song[] = parseSongs(song.list);
    const total: number = song.totalnum !== undefined ? song.totalnum : items.length;
    return { songs: items, total: total, hasMore: page * pageSize < total };
  }

  private static async searchMusicu(keyword: string, page: number, pageSize: number): Promise<SearchPage> {
    const raw: string = cookie();
    const comm: QQComm = {
      ct: 19,
      cv: '1859',
      uin: raw.length === 0 ? '0' : rawUin(raw)
    };
    const auth: string = musicKey(raw);
    if (auth.length > 0) {
      comm.authst = auth;
    }
    const body: QQSearchBody = {
      comm: comm,
      req: {
        module: 'music.search.SearchCgiService',
        method: 'DoSearchForQQMusicDesktop',
        param: {
          query: keyword,
          grp: 1,
          num_per_page: pageSize,
          page_num: page,
          search_type: 0
        }
      }
    };
    const text: string = await QQApi.postJson('https://u.y.qq.com/cgi-bin/musicu.fcg', JSON.stringify(body));
    const root: QQMusicuResponse = JSON.parse(text) as QQMusicuResponse;
    const req: QQMusicuBody | undefined = root.req;
    if (req === undefined) {
      throw new Error('QQ 音乐搜索没有返回 req');
    }
    const code: number = req.code !== undefined ? req.code : -1;
    if (code !== 0) {
      throw new Error('QQ 音乐搜索返回 ' + code.toString());
    }
    if (req.data === undefined || req.data.body === undefined || req.data.body.song === undefined) {
      throw new Error('QQ 音乐搜索没有返回歌曲列表');
    }
    const song: QQMusicuSong = req.data.body.song;
    const items: Song[] = parseSongs(song.list);
    const total: number = song.totalnum !== undefined ? song.totalnum : items.length;
    return { songs: items, total: total, hasMore: page * pageSize < total };
  }

  static async searchSongs(keyword: string, page: number = 1, pageSize: number = 30): Promise<SearchPage> {
    const n: number = Math.min(Math.max(pageSize, 1), 50);
    const p: number = Math.max(page, 1);
    let lastError: Error = new Error('QQ 音乐搜索没有响应');
    if (QQApi.isLoggedIn()) {
      try {
        return await QQApi.searchMusicu(keyword, p, n);
      } catch (err) {
        lastError = err as Error;
      }
    }
    const hosts: string[] = [SEARCH_HOST, FALLBACK_SEARCH_HOST];
    for (let i = 0; i < hosts.length; i++) {
      try {
        const result: SearchPage | null = await QQApi.searchShc(hosts[i], keyword, p, n);
        if (result !== null) {
          return result;
        }
      } catch (err) {
        lastError = err as Error;
      }
    }
    try {
      return await QQApi.searchMusicu(keyword, p, n);
    } catch (err) {
      lastError = err as Error;
    }
    throw lastError;
  }

  static async lyric(song: Song): Promise<LyricLine[]> {
    const mid: string = song.id.length > 0 ? song.id : (song.playId !== undefined ? song.playId : '');
    if (mid.length === 0) {
      return [];
    }
    const raw: string = cookie();
    const comm: QQComm = {
      uin: raw.length === 0 ? '0' : rawUin(raw),
      format: 'json',
      ct: 24,
      cv: 0
    };
    const auth: string = musicKey(raw);
    if (auth.length > 0) {
      comm.authst = auth;
    }
    const body: QQLyricBody = {
      comm: comm,
      req: {
        module: 'music.musichallSong.PlayLyricInfo',
        method: 'GetPlayLyricInfo',
        param: { songMID: mid, format: 'json' }
      }
    };
    try {
      const text: string = await QQApi.postJson('https://u.y.qq.com/cgi-bin/musicu.fcg', JSON.stringify(body));
      const root: QQLyricResponse = JSON.parse(text) as QQLyricResponse;
      if (root.req === undefined || root.req.data === undefined) {
        return [];
      }
      const origin: LyricLine[] = parseLrc(decodeBase64Text(root.req.data.lyric !== undefined ? root.req.data.lyric : ''));
      if (origin.length === 0) {
        return [];
      }
      const translated: LyricLine[] = parseLrc(
        decodeBase64Text(root.req.data.trans !== undefined ? root.req.data.trans : '')
      );
      return translated.length === 0 ? origin : mergeTranslation(origin, translated);
    } catch (err) {
      return [];
    }
  }

  /** 当前登录 QQ 账号创建 / 收藏的歌单。 */
  static async userPlaylists(): Promise<Playlist[]> {
    const raw: string = cookie();
    const uid: string = uin(raw);
    if (uid === '0') {
      return [];
    }
    const out: Playlist[] = [];
    const seen: string[] = [];
    const author: string = AppStore.getSourceCookie(SOURCE_QQ).length > 0 ? 'QQ 音乐' : 'QQ 音乐';
    try {
      const url: string = 'https://c.y.qq.com/rsc/fcgi-bin/fcg_user_created_diss' +
        '?hostuin=' + uid + '&sin=0&size=200&g_tk=5381&loginUin=' + uid +
        '&hostUin=0&format=json&inCharset=utf8&outCharset=utf-8' +
        '&notice=0&platform=yqq.json&needNewCode=0';
      const text: string = await QQApi.getJson(url);
      const root: QQCreatedDiss = JSON.parse(text) as QQCreatedDiss;
      const list: QQDissItem[] = root.data !== undefined && root.data.disslist !== undefined ? root.data.disslist : [];
      for (let i = 0; i < list.length; i++) {
        const item: QQDissItem = list[i];
        const idValue: string | number | undefined = item.tid;
        if (idValue === undefined) {
          continue;
        }
        const id: string = idValue.toString().trim();
        if (id.length === 0 || id === '0' || seen.indexOf(id) >= 0) {
          continue;
        }
        seen.push(id);
        let name: string = decodeHtml(item.diss_name !== undefined ? item.diss_name : '');
        const dirid: number = item.dirid !== undefined ? item.dirid : 0;
        if (dirid === 201 && name.length === 0) {
          name = '我喜欢';
        }
        out.push({
          id: id,
          name: name,
          cover: toHttps(item.diss_cover !== undefined ? item.diss_cover : ''),
          intro: '',
          author: author,
          playCount: item.listen_num !== undefined ? item.listen_num :
            (item.listennum !== undefined ? item.listennum : 0),
          songCount: item.song_cnt !== undefined ? item.song_cnt : 0,
          special: false,
          source: SOURCE_QQ
        });
      }
    } catch (err) {
      // 收藏歌单继续尝试
    }
    try {
      const url: string = 'https://c.y.qq.com/fav/fcgi-bin/fcg_get_profile_order_asset.fcg' +
        '?ct=20&cid=205360956&userid=' + uid + '&reqtype=3&sin=0&ein=200' +
        '&format=json&g_tk=5381&loginUin=' + uid;
      const text: string = await QQApi.getJson(url);
      const root: QQCollectedResponse = JSON.parse(text) as QQCollectedResponse;
      const list: QQCollectedDiss[] = root.data !== undefined && root.data.cdlist !== undefined ? root.data.cdlist : [];
      for (let i = 0; i < list.length; i++) {
        const item: QQCollectedDiss = list[i];
        const idValue: string | number | undefined = item.dissid;
        if (idValue === undefined) {
          continue;
        }
        const id: string = idValue.toString().trim();
        if (id.length === 0 || id === '0' || seen.indexOf(id) >= 0) {
          continue;
        }
        seen.push(id);
        out.push({
          id: id,
          name: decodeHtml(item.dissname !== undefined ? item.dissname : ''),
          cover: toHttps(item.logo !== undefined ? item.logo : ''),
          intro: '',
          author: author,
          playCount: item.listennum !== undefined ? item.listennum : 0,
          songCount: item.songnum !== undefined ? item.songnum : 0,
          special: false,
          source: SOURCE_QQ
        });
      }
    } catch (err) {
      // 忽略
    }
    return out;
  }

  static async recommendedPlaylists(limit: number = 10): Promise<Playlist[]> {
    const count: number = Math.min(Math.max(limit, 1), 50);
    const url: string = 'https://c.y.qq.com/splcloud/fcgi-bin/fcg_get_diss_by_tag.fcg' +
      '?picmid=1&g_tk=5381&loginUin=0&hostUin=0&format=json' +
      '&inCharset=utf8&outCharset=utf-8&notice=0&platform=yqq.json' +
      '&needNewCode=0&categoryId=10000000&sortId=5&sin=0&ein=' + (count - 1).toString();
    try {
      const text: string = await QQApi.getJson(url);
      const root: QQRecommendResponse = JSON.parse(text) as QQRecommendResponse;
      const list: QQDissRaw[] = root.data !== undefined && root.data.list !== undefined ? root.data.list : [];
      const out: Playlist[] = [];
      for (let i = 0; i < list.length; i++) {
        const item: Playlist | null = normalizePlaylist(list[i]);
        if (item !== null) {
          out.push(item);
        }
      }
      return out;
    } catch (err) {
      return [];
    }
  }

  private static async playlistInfo(id: string): Promise<QQPlaylistInfo> {
    const now: number = Date.now();
    if (now - QQApi.playlistCacheAt < PLAYLIST_TTL_MS) {
      const cached: QQPlaylistInfo | undefined = QQApi.playlistCache.get(id);
      if (cached !== undefined) {
        return cached;
      }
    }
    const url: string = 'https://c.y.qq.com/qzone/fcg-bin/fcg_ucc_getcdinfo_byids_cp.fcg' +
      '?type=1&json=1&utf8=1&onlysong=0&format=json&disstid=' + encodeURIComponent(id);
    const text: string = await QQApi.getJson(url);
    const root: QQPlaylistResponse = JSON.parse(text) as QQPlaylistResponse;
    const list: QQPlaylistInfo[] = root.cdlist !== undefined ? root.cdlist : [];
    if (list.length === 0) {
      throw new Error('QQ 音乐歌单不存在或无法访问');
    }
    if (QQApi.playlistCache.size > 16) {
      QQApi.playlistCache.clear();
    }
    QQApi.playlistCache.set(id, list[0]);
    QQApi.playlistCacheAt = now;
    return list[0];
  }

  static async playlistDetail(id: string): Promise<Playlist | null> {
    try {
      const cd: QQPlaylistInfo = await QQApi.playlistInfo(id);
      const cover: string = cd.logo !== undefined && cd.logo.length > 0 ? cd.logo :
        (cd.cover !== undefined ? cd.cover : '');
      return {
        id: id,
        name: decodeHtml(cd.dissname !== undefined ? cd.dissname : ''),
        cover: toHttps(cover),
        intro: decodeHtml(cd.intro !== undefined ? cd.intro : ''),
        author: cd.nickname !== undefined ? cd.nickname : '',
        playCount: cd.visitnum !== undefined ? cd.visitnum : 0,
        songCount: cd.songnum !== undefined ? cd.songnum : 0,
        special: false,
        source: SOURCE_QQ
      };
    } catch (err) {
      return null;
    }
  }

  static async playlistTracks(id: string): Promise<SearchPage> {
    const cd: QQPlaylistInfo = await QQApi.playlistInfo(id);
    const songs: Song[] = parseSongs(cd.songlist);
    return { songs: songs, total: songs.length, hasMore: false };
  }

  private static async requestPurl(mid: string, filename: string, uinOverride: string): Promise<string> {
    const raw: string = cookie();
    const comm: QQComm = {
      uin: uinOverride,
      format: 'json',
      ct: 19,
      cv: 0
    };
    const auth: string = musicKey(raw);
    if (auth.length > 0) {
      comm.authst = auth;
    }
    const loginType: number = Number.parseInt(cookieValue(raw, 'login_type'), 10);
    if (!Number.isNaN(loginType) && (loginType === 1 || loginType === 2)) {
      comm.tmeLoginType = loginType;
    }
    const param: QQPurlParam = {
      guid: QQApi.guid(),
      songmid: [mid],
      songtype: [0],
      uin: uinOverride,
      loginflag: 1,
      platform: '20'
    };
    if (filename.length > 0) {
      param.filename = [filename];
    }
    const body: QQPurlBody = {
      req_0: {
        module: 'vkey.GetVkeyServer',
        method: 'CgiGetVkey',
        param: param
      },
      comm: comm
    };
    const url: string = 'https://u.y.qq.com/cgi-bin/musicu.fcg?-=getplaysongvkey&g_tk=5381' +
      '&loginUin=' + encodeURIComponent(uinOverride) +
      '&hostUin=0&format=json&inCharset=utf8&outCharset=utf-8&notice=0' +
      '&platform=yqq.json&needNewCode=0';
    const text: string = await QQApi.postJson(url, JSON.stringify(body));
    const root: QQPurlResponse = JSON.parse(text) as QQPurlResponse;
    if (root.req_0 === undefined || root.req_0.data === undefined) {
      return '';
    }
    const data: QQPurlData = root.req_0.data;
    if (data.midurlinfo === undefined || data.midurlinfo.length === 0) {
      return '';
    }
    const purl: string = data.midurlinfo[0].purl !== undefined ? data.midurlinfo[0].purl : '';
    if (purl.length === 0) {
      return '';
    }
    const sip: string[] = data.sip !== undefined ? data.sip : [];
    let host: string = sip.length > 0 ? sip[0] : 'https://dl.stream.qqmusic.qq.com/';
    host = toHttps(host);
    if (host.endsWith('/') && purl.startsWith('/')) {
      return host + purl.substring(1);
    }
    return host + purl;
  }

  private static guidCache: string = '';

  private static guid(): string {
    if (QQApi.guidCache.length === 0) {
      QQApi.guidCache = Math.floor(1000000000 + Math.random() * 9000000000).toString();
    }
    return QQApi.guidCache;
  }

  static async songUrl(song: Song): Promise<ResolveResult> {
    if (song.id.trim().length === 0) {
      return { url: '', error: 'QQ 音乐歌曲 ID 为空', source: SOURCE_QQ };
    }
    const mid: string = song.id;
    const mm: string = song.playSubId !== undefined && song.playSubId.length > 0 ? song.playSubId : mid;
    const raw: string = cookie();
    const quality: string = AppStore.getSourceQuality(SOURCE_QQ);
    interface QQVariant {
      prefix: string;
      ext: string;
    }
    const allVariants: QQVariant[] = [
      { prefix: 'M800', ext: 'mp3' },
      { prefix: 'M500', ext: 'mp3' },
      { prefix: 'F000', ext: 'flac' },
      { prefix: 'C400', ext: 'm4a' },
      { prefix: 'RS01', ext: 'flac' }
    ];
    let order: string[] = ['M800', 'M500', 'F000', 'C400', 'RS01'];
    if (quality === '128') {
      order = ['M500', 'M800', 'F000', 'C400', 'RS01'];
    } else if (quality === 'lossless') {
      order = ['F000', 'RS01', 'M800', 'M500', 'C400'];
    } else if (quality === 'hires') {
      order = ['RS01', 'F000', 'M800', 'M500', 'C400'];
    }
    const uins: string[] = [];
    if (raw.length === 0) {
      uins.push('0');
    } else {
      uins.push(rawUin(raw));
      const digits: string = uin(raw);
      if (digits !== rawUin(raw)) {
        uins.push(digits);
      }
    }
    let lastError: string = 'QQ 音乐未返回可播放地址';
    for (let u = 0; u < uins.length; u++) {
      for (let i = 0; i < order.length; i++) {
        let variant: QQVariant | null = null;
        for (let j = 0; j < allVariants.length; j++) {
          if (allVariants[j].prefix === order[i]) {
            variant = allVariants[j];
          }
        }
        if (variant === null) {
          continue;
        }
        const filename: string = variant.prefix + mm + mm + '.' + variant.ext;
        try {
          const url: string = await QQApi.requestPurl(mid, filename, uins[u]);
          if (url.length > 0) {
            return { url: url, error: '', source: SOURCE_QQ };
          }
        } catch (err) {
          lastError = (err as Error).message;
        }
      }
    }
    for (let u = 0; u < uins.length; u++) {
      try {
        const url: string = await QQApi.requestPurl(mid, '', uins[u]);
        if (url.length > 0) {
          return { url: url, error: '', source: SOURCE_QQ };
        }
      } catch (err) {
        lastError = (err as Error).message;
      }
    }
    return { url: '', error: lastError, source: SOURCE_QQ };
  }
}
