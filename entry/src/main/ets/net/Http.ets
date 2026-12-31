import { http } from '@kit.NetworkKit';

const DEFAULT_TIMEOUT_MS: number = 20000;

export interface HttpOptions {
  headers?: Record<string, string>;
  body?: string;
  timeoutMs?: number;
}

function buildOptions(options: HttpOptions, method: http.RequestMethod): http.HttpRequestOptions {
  const emptyHeaders: Record<string, string> = {};
  const result: http.HttpRequestOptions = {
    method: method,
    header: options.headers !== undefined ? options.headers : emptyHeaders,
    expectDataType: http.HttpDataType.STRING,
    connectTimeout: 15000,
    readTimeout: options.timeoutMs !== undefined ? options.timeoutMs : DEFAULT_TIMEOUT_MS
  };
  if (options.body !== undefined) {
    result.extraData = options.body;
  }
  return result;
}

/** 通用 HTTP 文本请求；非 200 抛错。 */
export async function requestText(url: string, method: string, options: HttpOptions): Promise<string> {
  const req: http.HttpRequest = http.createHttp();
  try {
    const resp: http.HttpResponse = await req.request(
      url,
      buildOptions(options, method === 'POST' ? http.RequestMethod.POST : http.RequestMethod.GET)
    );
    const code: number = resp.responseCode as number;
    if (code !== 200) {
      throw new Error('HTTP ' + code.toString());
    }
    return resp.result as string;
  } finally {
    req.destroy();
  }
}

export function cookieValue(cookie: string, name: string): string {
  if (cookie.length === 0) {
    return '';
  }
  const parts: string[] = cookie.split(';');
  const prefix: string = name + '=';
  for (let i = 0; i < parts.length; i++) {
    const part: string = parts[i].trim();
    if (part.startsWith(prefix)) {
      return part.substring(prefix.length);
    }
  }
  return '';
}

/** HTML 实体解码（各平台接口偶尔会给转义过的标题）。 */
export function decodeHtml(value: string): string {
  return value
    .replace(/&nbsp;/g, ' ')
    .replace(/&apos;/g, '\'')
    .replace(/&#39;/g, '\'')
    .replace(/&quot;/g, '"')
    .replace(/&lt;/g, '<')
    .replace(/&gt;/g, '>')
    .replace(/&amp;/g, '&')
    .trim();
}

/** 剥掉 JSONP 外壳：`callback({...})` → `{...}`。 */
export function stripJsonp(body: string): string {
  const text: string = body.trim();
  if (text.startsWith('{')) {
    return text;
  }
  const open: number = text.indexOf('(');
  const close: number = text.lastIndexOf(')');
  if (open >= 0 && close > open) {
    return text.substring(open + 1, close);
  }
  return text;
}

export function toHttps(url: string): string {
  if (url.startsWith('http://')) {
    return 'https://' + url.substring(7);
  }
  return url;
}
