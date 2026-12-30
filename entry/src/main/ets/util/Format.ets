export function formatDuration(ms: number): string {
  if (ms <= 0) {
    return '00:00';
  }
  const totalSeconds: number = Math.floor(ms / 1000);
  const minutes: number = Math.floor(totalSeconds / 60);
  const seconds: number = totalSeconds % 60;
  const minuteText: string = minutes < 10 ? '0' + minutes.toString() : minutes.toString();
  const secondText: string = seconds < 10 ? '0' + seconds.toString() : seconds.toString();
  return minuteText + ':' + secondText;
}

export function formatCount(count: number): string {
  if (count >= 100000000) {
    return (count / 100000000).toFixed(1) + '亿';
  }
  if (count >= 10000) {
    return (count / 10000).toFixed(1) + '万';
  }
  return count.toString();
}

export function imageUrl(url: string, size: number): string {
  if (url.length === 0) {
    return '';
  }
  let result: string = url;
  if (result.startsWith('http://')) {
    result = 'https://' + result.substring(7);
  }
  if (result.indexOf('?') < 0) {
    result = result + '?param=' + size.toString() + 'y' + size.toString();
  }
  return result;
}

