import { webview } from '@kit.ArkWeb';
import { promptAction } from '@kit.ArkUI';
import { AppStore } from '../store/AppStore';
import {
  C_BG,
  C_ON_ACCENT,
  C_RED,
  C_TEXT,
  C_TEXT_SUB,
  C_TEXT_WEAK
} from '../theme/Theme';
import {
  SOURCE_BILIBILI,
  SOURCE_KUGOU,
  SOURCE_KUWO,
  SOURCE_NETEASE,
  SOURCE_QQ,
  SOURCE_YOUTUBE,
  sourceLabel
} from '../model/Source';
import { I_CHEVRON_LEFT, I_CLOSE } from '../theme/Icons';
import { CircleIconButton } from '../components/CircleIconButton';
import { IconGlyph } from '../components/IconGlyph';

/** 各数据源的网页登录地址与 Cookie 校验规则。 */
export function loginUrl(source: string): string {
  if (source === SOURCE_NETEASE) {
    return 'https://music.163.com/#/login';
  }
  if (source === SOURCE_QQ) {
    return 'https://y.qq.com/';
  }
  if (source === SOURCE_KUWO) {
    return 'https://www.kuwo.cn/';
  }
  if (source === SOURCE_KUGOU) {
    return 'https://www.kugou.com/';
  }
  if (source === SOURCE_BILIBILI) {
    return 'https://m.bilibili.com/';
  }
  if (source === SOURCE_YOUTUBE) {
    return 'https://www.youtube.com/';
  }
  return '';
}

function hasCookie(cookie: string, name: string): boolean {
  return cookie.indexOf(name + '=') >= 0;
}

/** 粗略判断 Cookie 是否包含登录态字段。 */
export function hasLoginCookie(source: string, cookie: string): boolean {
  if (source === SOURCE_NETEASE) {
    return hasCookie(cookie, 'MUSIC_U');
  }
  if (source === SOURCE_QQ) {
    return hasCookie(cookie, 'qm_keyst') || hasCookie(cookie, 'qqmusic_key');
  }
  if (source === SOURCE_KUWO) {
    return hasCookie(cookie, 'userid') && (hasCookie(cookie, 'sid') || hasCookie(cookie, 'websid'));
  }
  if (source === SOURCE_KUGOU) {
    return hasCookie(cookie, 'token') && hasCookie(cookie, 'userid');
  }
  if (source === SOURCE_BILIBILI) {
    return hasCookie(cookie, 'SESSDATA');
  }
  if (source === SOURCE_YOUTUBE) {
    return hasCookie(cookie, 'SAPISID') || hasCookie(cookie, '__Secure-3PSID');
  }
  return cookie.length > 0;
}

@Component
export struct WebLoginPage {
  source: string = SOURCE_NETEASE;
  onClose: () => void = () => {};
  onDone: () => void = () => {};
  @State url: string = '';
  @State progress: number = 0;
  @State saving: boolean = false;
  @State hint: string = '';
  private controller: webview.WebviewController = new webview.WebviewController();

  aboutToAppear(): void {
    this.url = loginUrl(this.source);
  }

  private grabCookies(): void {
    if (this.url.length === 0) {
      return;
    }
    try {
      const cookie: string = webview.WebCookieManager.fetchCookieSync(this.url);
      if (hasLoginCookie(this.source, cookie)) {
        this.hint = '已检测到登录信息';
      } else {
        this.hint = '';
      }
    } catch (err) {
      this.hint = '';
    }
  }

  private async save(): Promise<void> {
    if (this.saving) {
      return;
    }
    this.saving = true;
    try {
      const cookie: string = webview.WebCookieManager.fetchCookieSync(this.url);
      if (cookie.length === 0) {
        promptAction.showToast({ message: '还没有拿到 Cookie，请先完成登录' });
        this.saving = false;
        return;
      }
      if (!hasLoginCookie(this.source, cookie)) {
        promptAction.showToast({ message: 'Cookie 里没有登录态，请确认已经登录成功' });
        this.saving = false;
        return;
      }
      await AppStore.setSourceCookie(this.source, cookie);
      promptAction.showToast({ message: sourceLabel(this.source) + ' 已登录' });
      this.saving = false;
      this.onDone();
    } catch (err) {
      this.saving = false;
      promptAction.showToast({ message: '获取 Cookie 失败：' + (err as Error).message });
    }
  }

  build() {
    Column() {
      Row({ space: 4 }) {
        CircleIconButton({
          icon: I_CHEVRON_LEFT,
          iconSize: 22,
          buttonSize: 40,
          onTap: () => {
            this.onClose();
          }
        })
        Text(sourceLabel(this.source) + ' 登录')
          .fontSize(17)
          .fontWeight(FontWeight.Medium)
          .fontColor(C_TEXT)
          .layoutWeight(1)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Button(this.saving ? '保存中' : '完成登录')
          .height(34)
          .fontSize(13)
          .fontColor(C_ON_ACCENT)
          .backgroundColor(C_RED)
          .borderRadius(17)
          .padding({ left: 14, right: 14 })
          .enabled(!this.saving)
          .onClick(() => {
            this.save();
          })
      }
      .width('100%')
      .height(56)
      .padding({ left: 10, right: 12 })
      .alignItems(VerticalAlign.Center)

      if (this.progress < 100) {
        Progress({ value: this.progress, total: 100, type: ProgressType.Linear })
          .width('100%')
          .height(2)
          .color(C_RED)
      }

      if (this.url.length === 0) {
        Column({ space: 10 }) {
          IconGlyph({ symbol: I_CLOSE, iconSize: 36, color: C_TEXT_WEAK })
          Text('这个数据源暂不支持网页登录')
            .fontSize(14)
            .fontColor(C_TEXT_SUB)
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        Web({ src: this.url, controller: this.controller })
          .width('100%')
          .layoutWeight(1)
          .javaScriptAccess(true)
          .domStorageAccess(true)
          .fileAccess(true)
          .onProgressChange((event: OnProgressChangeEvent) => {
            this.progress = event.newProgress;
          })
          .onPageEnd(() => {
            this.grabCookies();
          })
      }

      Row() {
        Text(this.hint.length > 0 ? this.hint + ' · 点右上角完成登录' : '在网页里登录后点右上角「完成登录」')
          .fontSize(11)
          .fontColor(C_TEXT_WEAK)
          .maxLines(2)
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 8, bottom: 10 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(C_BG)
  }
}
