import { LyricLine } from '../model/Models';

const TIME_PATTERN: string = '\\[(\\d{1,3}):(\\d{2})(?:[.:](\\d{1,3}))?\\]';

function fractionToMs(fraction: string): number {
  if (fraction.length === 0) {
    return 0;
  }
  if (fraction.length === 1) {
    return parseInt(fraction) * 100;
  }
  if (fraction.length === 2) {
    return parseInt(fraction) * 10;
  }
  if (fraction.length === 3) {
    return parseInt(fraction);
  }
  return parseInt(fraction.substring(0, 3));
}

export function parseLrc(text: string): LyricLine[] {
  const result: LyricLine[] = [];
  if (text.length === 0) {
    return result;
  }
  const rows: string[] = text.split('\n');
  const regex: RegExp = new RegExp(TIME_PATTERN, 'g');
  for (let i = 0; i < rows.length; i++) {
    const row: string = rows[i].trim();
    if (row.length === 0) {
      continue;
    }
    const cleanText: string = row.replace(new RegExp('\\[[^\\]]*\\]', 'g'), '').trim();
    if (cleanText.length === 0) {
      continue;
    }
    regex.lastIndex = 0;
    let match: RegExpExecArray | null = regex.exec(row);
    while (match !== null) {
      const minutes: number = parseInt(match[1]);
      const seconds: number = parseInt(match[2]);
      const fraction: string = match[3] !== undefined ? match[3] : '';
      const timeMs: number = minutes * 60 * 1000 + seconds * 1000 + fractionToMs(fraction);
      result.push({ timeMs: timeMs, text: cleanText, translation: '' });
      match = regex.exec(row);
    }
  }
  result.sort((a: LyricLine, b: LyricLine): number => a.timeMs - b.timeMs);
  return result;
}

export function mergeTranslation(origin: LyricLine[], translation: LyricLine[]): LyricLine[] {
  if (translation.length === 0) {
    return origin;
  }
  const translated: LyricLine[] = translation.slice();
  for (let i = 0; i < origin.length; i++) {
    const line: LyricLine = origin[i];
    for (let j = 0; j < translated.length; j++) {
      const candidate: LyricLine = translated[j];
      if (Math.abs(candidate.timeMs - line.timeMs) <= 300) {
        line.translation = candidate.text;
        break;
      }
    }
  }
  return origin;
}

export function lyricIndexAt(lines: LyricLine[], positionMs: number): number {
  if (lines.length === 0) {
    return -1;
  }
  let index: number = -1;
  for (let i = 0; i < lines.length; i++) {
    if (lines[i].timeMs <= positionMs) {
      index = i;
    } else {
      break;
    }
  }
  return index;
}

