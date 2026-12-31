import { LyricLine, Playlist, PlaylistWithSongs, ResolveResult, SearchPage, Song } from '../model/Models';
import { NeteaseApi } from './NeteaseApi';
import { QQApi } from './QQApi';
import { KuwoApi } from './KuwoApi';
import { FALLBACK_ORDER, SOURCE_KUWO, SOURCE_NETEASE, SOURCE_QQ, sourceLabel } from '../model/Source';

/** 一个数据源的搜索结果（聚合搜索按源分组）。 */
export interface SourceSearchGroup {
  source: string;
  label: string;
  songs: Song[];
  total: number;
  hasMore: boolean;
  error: string;
  page: number;
}

function emptyGroup(source: string, page: number, error: string): SourceSearchGroup {
  return { source: source, label: sourceLabel(source), songs: [], total: 0, hasMore: false, error: error, page: page };
}

export class MusicApi {
  /** 单源搜索。未接入的源返回带错误的空组，不抛异常。 */
  static async searchSource(source: string, keyword: string, page: number = 1, pageSize: number = 30): Promise<SourceSearchGroup> {
    try {
      let result: SearchPage;
      if (source === SOURCE_NETEASE) {
        result = await NeteaseApi.searchSongs(keyword, page, pageSize);
      } else if (source === SOURCE_QQ) {
        result = await QQApi.searchSongs(keyword, page, pageSize);
      } else if (source === SOURCE_KUWO) {
        result = await KuwoApi.searchSongs(keyword, page, pageSize);
      } else {
        return emptyGroup(source, page, sourceLabel(source) + ' 搜索暂未接入');
      }
      return {
        source: source,
        label: sourceLabel(source),
        songs: result.songs,
        total: result.total,
        hasMore: result.hasMore,
        error: '',
        page: page
      };
    } catch (err) {
      return emptyGroup(source, page, (err as Error).message);
    }
  }

  /** 聚合搜索：并发请求各源，单个源失败不影响其它源。 */
  static async searchAll(keyword: string, page: number = 1, pageSize: number = 30): Promise<SourceSearchGroup[]> {
    const sources: string[] = FALLBACK_ORDER;
    const tasks: Promise<SourceSearchGroup>[] = [];
    for (let i = 0; i < sources.length; i++) {
      tasks.push(MusicApi.searchSource(sources[i], keyword, page, pageSize));
    }
    return Promise.all(tasks);
  }

  /** 按数据源解析播放地址。 */
  static async resolveBySource(song: Song): Promise<ResolveResult> {
    const source: string = song.source !== undefined && song.source.length > 0 ? song.source : SOURCE_NETEASE;
    if (source === SOURCE_NETEASE) {
      return NeteaseApi.songUrl(song.id);
    }
    if (source === SOURCE_QQ) {
      return QQApi.songUrl(song);
    }
    if (source === SOURCE_KUWO) {
      return KuwoApi.songUrl(song);
    }
    return { url: '', error: sourceLabel(source) + ' 播放暂未接入', source: source };
  }

  /** 解析播放地址；首选源失败时按跨源顺序搜索同名歌曲再取链。 */
  static async resolveSong(song: Song): Promise<ResolveResult> {
    const primary: ResolveResult = await MusicApi.resolveBySource(song);
    if (primary.url.length > 0) {
      return primary;
    }
    const keyword: string = (song.name + ' ' + song.artist).trim();
    if (keyword.length === 0) {
      return primary;
    }
    const ownSource: string = song.source !== undefined && song.source.length > 0 ? song.source : SOURCE_NETEASE;
    for (let i = 0; i < FALLBACK_ORDER.length; i++) {
      const source: string = FALLBACK_ORDER[i];
      if (source === ownSource) {
        continue;
      }
      try {
        const group: SourceSearchGroup = await MusicApi.searchSource(source, keyword, 1, 5);
        for (let j = 0; j < group.songs.length; j++) {
          const candidate: Song = group.songs[j];
          if (!MusicApi.isSameSong(song, candidate)) {
            continue;
          }
          const resolved: ResolveResult = await MusicApi.resolveBySource(candidate);
          if (resolved.url.length > 0) {
            return resolved;
          }
        }
      } catch (err) {
        // 继续下一个源
      }
    }
    return primary;
  }

  private static normalize(value: string): string {
    return value.toLowerCase().replace(/[\s\-_/()（）\[\]【】.·]/g, '');
  }

  /** 跨源兜底时判断是不是同一首歌：歌名与歌手至少各有一个相同。 */
  static isSameSong(a: Song, b: Song): boolean {
    const nameA: string = MusicApi.normalize(a.name);
    const nameB: string = MusicApi.normalize(b.name);
    if (nameA.length === 0 || nameB.length === 0) {
      return false;
    }
    if (nameA !== nameB && nameA.indexOf(nameB) < 0 && nameB.indexOf(nameA) < 0) {
      return false;
    }
    const artistA: string = MusicApi.normalize(a.artist);
    const artistB: string = MusicApi.normalize(b.artist);
    if (artistA.length === 0 || artistB.length === 0) {
      return true;
    }
    return artistA === artistB || artistA.indexOf(artistB) >= 0 || artistB.indexOf(artistA) >= 0;
  }

  /** 按数据源取歌词；该源没有歌词时尝试从网易云按歌名匹配。 */
  static async lyric(song: Song): Promise<LyricLine[]> {
    const source: string = song.source !== undefined && song.source.length > 0 ? song.source : SOURCE_NETEASE;
    try {
      if (source === SOURCE_NETEASE) {
        return await NeteaseApi.lyric(song.id);
      }
      if (source === SOURCE_QQ) {
        const lines: LyricLine[] = await QQApi.lyric(song);
        if (lines.length > 0) {
          return lines;
        }
      }
    } catch (err) {
      // 回退网易云
    }
    if (source === SOURCE_NETEASE) {
      return [];
    }
    try {
      const group: SourceSearchGroup = await MusicApi.searchSource(SOURCE_NETEASE, song.name + ' ' + song.artist, 1, 3);
      for (let i = 0; i < group.songs.length; i++) {
        const candidate: Song = group.songs[i];
        if (!MusicApi.isSameSong(song, candidate)) {
          continue;
        }
        const lines: LyricLine[] = await NeteaseApi.lyric(candidate.id);
        if (lines.length > 0) {
          return lines;
        }
      }
    } catch (err) {
      // 无歌词
    }
    return [];
  }

  /** 按数据源加载歌单详情与曲目。 */
  static async playlistWithSongs(playlist: Playlist): Promise<PlaylistWithSongs> {
    const source: string = playlist.source !== undefined && playlist.source.length > 0 ? playlist.source : SOURCE_NETEASE;
    if (source === SOURCE_QQ) {
      const detail: Playlist | null = await QQApi.playlistDetail(playlist.id);
      const page: SearchPage = await QQApi.playlistTracks(playlist.id);
      return { playlist: detail !== null ? detail : playlist, songs: page.songs };
    }
    if (source === SOURCE_KUWO) {
      const detail: Playlist | null = await KuwoApi.playlistDetail(playlist.id);
      let songs: Song[] = [];
      let page: number = 1;
      while (page <= 5) {
        const result: SearchPage = await KuwoApi.playlistTracks(playlist.id, page, 100);
        songs = songs.concat(result.songs);
        if (!result.hasMore) {
          break;
        }
        page += 1;
      }
      return { playlist: detail !== null ? detail : playlist, songs: songs };
    }
    return NeteaseApi.playlistWithSongs(playlist.id);
  }

  /** 各源推荐歌单（首页/曲库用）。 */
  static async recommendedPlaylists(source: string, limit: number = 12): Promise<Playlist[]> {
    try {
      if (source === SOURCE_NETEASE) {
        return await NeteaseApi.recommendedPlaylists(limit);
      }
      if (source === SOURCE_QQ) {
        return await QQApi.recommendedPlaylists(limit);
      }
      if (source === SOURCE_KUWO) {
        return await KuwoApi.recommendedPlaylists(limit);
      }
    } catch (err) {
      return [];
    }
    return [];
  }
}
