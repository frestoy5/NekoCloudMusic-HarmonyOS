import { image } from '@kit.ImageKit';
import { http } from '@kit.NetworkKit';
import { imageUrl } from '../util/Format';

interface CacheEntry {
  url: string;
  pixel: image.PixelMap;
  at: number;
}

/**
 * 封面预解位图缓存（lxmusic CoverStore 同思路）：
 * 网络图 `Image(url)` 是异步的，在会被频繁重建的容器里（半模态、HDS 迷你栏）
 * 重建那一帧还没图，就会「黑一下再亮」。这里提前把封面解码成 PixelMap，
 * `Image(pixel)` 同步绘制，重建多少次都不闪。
 */
export class CoverStore {
  private static cache: CacheEntry[] = [];
  private static maxEntries: number = 12;
  private static pending: Map<string, Promise<image.PixelMap | null>> = new Map<string, Promise<image.PixelMap | null>>();

  static find(url: string): image.PixelMap | null {
    for (let i = 0; i < CoverStore.cache.length; i++) {
      if (CoverStore.cache[i].url === url) {
        return CoverStore.cache[i].pixel;
      }
    }
    return null;
  }

  static async pixelFor(cover: string, size: number = 240): Promise<image.PixelMap | null> {
    const url: string = imageUrl(cover, size);
    if (url.length === 0) {
      return null;
    }
    const cached: image.PixelMap | null = CoverStore.find(url);
    if (cached !== null) {
      return cached;
    }
    const existing: Promise<image.PixelMap | null> | undefined = CoverStore.pending.get(url);
    if (existing !== undefined) {
      return existing;
    }
    const task: Promise<image.PixelMap | null> = CoverStore.load(url);
    CoverStore.pending.set(url, task);
    return task;
  }

  private static async load(url: string): Promise<image.PixelMap | null> {
    try {
      const req: http.HttpRequest = http.createHttp();
      const resp: http.HttpResponse = await req.request(url, {
        method: http.RequestMethod.GET,
        expectDataType: http.HttpDataType.ARRAY_BUFFER,
        connectTimeout: 15000,
        readTimeout: 20000
      });
      req.destroy();
      const code: number = resp.responseCode as number;
      if (code !== 200 || !(resp.result instanceof ArrayBuffer)) {
        return null;
      }
      const source: image.ImageSource = image.createImageSource(resp.result as ArrayBuffer);
      const pixel: image.PixelMap = await source.createPixelMap();
      source.release();
      CoverStore.put(url, pixel);
      return pixel;
    } catch (err) {
      return null;
    } finally {
      CoverStore.pending.delete(url);
    }
  }

  private static put(url: string, pixel: image.PixelMap): void {
    // 同一地址只留一份；超了先丢最旧的
    CoverStore.cache = CoverStore.cache.filter((entry: CacheEntry): boolean => entry.url !== url);
    CoverStore.cache.push({ url: url, pixel: pixel, at: Date.now() });
    while (CoverStore.cache.length > CoverStore.maxEntries) {
      const dropped: CacheEntry | undefined = CoverStore.cache.shift();
      if (dropped !== undefined) {
        dropped.pixel.release();
      }
    }
  }
}
