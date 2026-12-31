/** 数据源定义。顺序与 Android 版 Source 枚举一致。 */
export interface SourceDef {
  id: string;
  label: string;
}

export const SOURCE_NETEASE: string = 'netease';
export const SOURCE_QQ: string = 'qq';
export const SOURCE_KUWO: string = 'kuwo';
export const SOURCE_KUGOU: string = 'kugou';
export const SOURCE_BILIBILI: string = 'bilibili';
export const SOURCE_YOUTUBE: string = 'youtube';
export const SOURCE_LOCAL: string = 'local';

export const ALL_SOURCES: SourceDef[] = [
  { id: SOURCE_NETEASE, label: '网易云音乐' },
  { id: SOURCE_QQ, label: 'QQ 音乐' },
  { id: SOURCE_KUWO, label: '酷我音乐' },
  { id: SOURCE_KUGOU, label: '酷狗音乐' },
  { id: SOURCE_BILIBILI, label: '哔哩哔哩' },
  { id: SOURCE_YOUTUBE, label: 'YouTube' }
];

export function sourceLabel(id: string): string {
  for (let i = 0; i < ALL_SOURCES.length; i++) {
    if (ALL_SOURCES[i].id === id) {
      return ALL_SOURCES[i].label;
    }
  }
  if (id === SOURCE_LOCAL) {
    return '本机音乐';
  }
  return id;
}

/** 跨源兜底顺序。 */
export const FALLBACK_ORDER: string[] = [
  SOURCE_NETEASE, SOURCE_QQ, SOURCE_KUWO, SOURCE_KUGOU, SOURCE_BILIBILI, SOURCE_YOUTUBE
];

/** 是否是可搜索的在线源（本机音乐不参与）。 */
export function isOnlineSource(id: string): boolean {
  return id !== SOURCE_LOCAL && id.length > 0;
}

export function sourceShortLabel(id: string): string {
  if (id === 'netease') {
    return '网易云';
  }
  if (id === 'qq') {
    return 'QQ';
  }
  if (id === 'kuwo') {
    return '酷我';
  }
  if (id === 'kugou') {
    return '酷狗';
  }
  if (id === 'bilibili') {
    return 'B站';
  }
  if (id === 'youtube') {
    return 'YouTube';
  }
  if (id === 'local') {
    return '本机';
  }
  return id;
}
