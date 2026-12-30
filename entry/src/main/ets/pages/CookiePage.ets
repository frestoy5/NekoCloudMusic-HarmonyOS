import { AppStore } from '../store/AppStore';
import { NeteaseApi } from '../net/NeteaseApi';
import { UserInfo } from '../model/Models';
import { promptAction } from '@kit.ArkUI';
import {
  C_BG,
  C_CARD,
  C_FILL_SOFT,
  C_ON_ACCENT,
  C_RED,
  C_RED_TINT,
  C_TEXT,
  C_TEXT_SUB,
  C_TEXT_WEAK,
  F_TITLE
} from '../theme/Theme';
import { I_CLOSE, I_KEY } from '../theme/Icons';
import { CircleIconButton } from '../components/CircleIconButton';
import { IconGlyph } from '../components/IconGlyph';

@Component
export struct CookiePage {
  onClose: () => void = () => {};
  @State cookieText: string = '';
  @State saving: boolean = false;

  aboutToAppear(): void {
    this.cookieText = AppStore.getCookie();
  }

  private async save(): Promise<void> {
    const value: string = this.cookieText.trim();
    if (value.length === 0) {
      promptAction.showToast({ message: '请先粘贴 Cookie' });
      return;
    }
    this.saving = true;
    await AppStore.setCookie(value);
    let valid: boolean = false;
    try {
      const info: UserInfo | null = await NeteaseApi.userInfo();
      valid = info !== null;
    } catch (err) {
      valid = false;
    }
    this.saving = false;
    promptAction.showToast({ message: valid ? 'Cookie 已保存' : 'Cookie 已保存，但未能验证账号' });
    this.onClose();
  }

  private async clear(): Promise<void> {
    await AppStore.setCookie('');
    promptAction.showToast({ message: '已清除登录信息' });
    this.onClose();
  }

  @Builder
  Step(index: number, text: string) {
    Row() {
      Row() {
        Text(index.toString())
          .fontSize(12)
          .fontWeight(FontWeight.Bold)
          .fontColor(C_TEXT)
      }
      .width(24)
      .height(24)
      .borderRadius(12)
      .backgroundColor(C_FILL_SOFT)
      .justifyContent(FlexAlign.Center)
      .alignItems(VerticalAlign.Center)
      Text(text)
        .fontSize(13)
        .fontColor(C_TEXT)
        .lineHeight(20)
        .layoutWeight(1)
        .margin({ left: 10 })
    }
    .width('100%')
    .margin({ top: 10 })
    .alignItems(VerticalAlign.Top)
  }

  build() {
    Column() {
      Row() {
        Text('导入 Cookie')
          .fontSize(F_TITLE)
          .fontWeight(FontWeight.Bold)
          .fontColor(C_TEXT)
        Blank()
        CircleIconButton({
          icon: I_CLOSE,
          iconSize: 20,
          buttonSize: 40,
          onTap: () => {
            this.onClose();
          }
        })
      }
      .width('100%')
      .height(60)
      .padding({ left: 18, right: 14 })
      .alignItems(VerticalAlign.Center)

      Scroll() {
        Column() {
          Row() {
            Row() {
              IconGlyph({ symbol: I_KEY, iconSize: 22, color: C_RED })
            }
            .width(44)
            .height(44)
            .borderRadius(22)
            .backgroundColor(C_RED_TINT)
            .justifyContent(FlexAlign.Center)
            .alignItems(VerticalAlign.Center)
            Column({ space: 3 }) {
              Text('网易云账号')
                .fontSize(16)
                .fontWeight(FontWeight.Bold)
                .fontColor(C_TEXT)
              Text('导入 Cookie 后可同步账号歌单与会员音质')
                .fontSize(12)
                .fontColor(C_TEXT_SUB)
            }
            .layoutWeight(1)
            .margin({ left: 12 })
            .alignItems(HorizontalAlign.Start)
          }
          .width('100%')
          .padding(15)
          .backgroundColor(C_CARD)
          .borderRadius(16)
          .alignItems(VerticalAlign.Center)

          Column() {
            Text('获取方式')
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor(C_TEXT)
              .width('100%')
            this.Step(1, '在浏览器登录 music.163.com。')
            this.Step(2, '打开开发者工具（或抓包工具），找到请求头里的 Cookie。')
            this.Step(3, '复制整串 Cookie，粘贴到下方。至少需要包含 MUSIC_U。')
          }
          .width('100%')
          .padding(15)
          .backgroundColor(C_CARD)
          .borderRadius(16)
          .margin({ top: 12 })
          .alignItems(HorizontalAlign.Start)

          Column() {
            Text('Cookie')
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor(C_TEXT)
              .width('100%')
            TextArea({ placeholder: '在此粘贴 Cookie', text: this.cookieText })
              .width('100%')
              .height(150)
              .fontSize(13)
              .fontColor(C_TEXT)
              .placeholderColor(C_TEXT_WEAK)
              .backgroundColor(C_FILL_SOFT)
              .borderRadius(12)
              .padding(12)
              .margin({ top: 10 })
              .onChange((value: string) => {
                this.cookieText = value;
              })
          }
          .width('100%')
          .padding(15)
          .backgroundColor(C_CARD)
          .borderRadius(16)
          .margin({ top: 12 })
          .alignItems(HorizontalAlign.Start)

          Button(this.saving ? '保存中…' : '保存')
            .width('100%')
            .height(46)
            .fontSize(15)
            .fontColor(C_ON_ACCENT)
            .backgroundColor(C_RED)
            .borderRadius(23)
            .margin({ top: 18 })
            .enabled(!this.saving)
            .onClick(() => {
              this.save();
            })

          if (this.cookieText.length > 0) {
            Button('清除登录信息')
              .width('100%')
              .height(44)
              .fontSize(14)
              .fontColor(C_RED)
              .backgroundColor(C_CARD)
              .borderRadius(22)
              .margin({ top: 10 })
              .onClick(() => {
                this.clear();
              })
          }

          Text('Cookie 只保存在本机，用于向网易云接口表明登录状态，不会上传到任何第三方服务器。')
            .fontSize(12)
            .fontColor(C_TEXT_WEAK)
            .lineHeight(18)
            .width('100%')
            .margin({ top: 16 })
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 4, bottom: 30 })
        .alignItems(HorizontalAlign.Start)
      }
      .layoutWeight(1)
      .width('100%')
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(C_BG)
  }
}
