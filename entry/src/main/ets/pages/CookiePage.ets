import { AppStore } from '../store/AppStore';
import { promptAction } from '@kit.ArkUI';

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
    this.saving = false;
    promptAction.showToast({ message: 'Cookie 已保存' });
    this.onClose();
  }

  private async clear(): Promise<void> {
    await AppStore.setCookie('');
    promptAction.showToast({ message: '已清除登录信息' });
    this.onClose();
  }

  build() {
    Column() {
      Row() {
        Text('‹')
          .fontSize(30)
          .fontColor('#2B2226')
          .padding({ left: 12, right: 12, top: 4, bottom: 4 })
          .onClick(() => {
            this.onClose();
          })
        Text('导入 Cookie')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#2B2226')
        Blank()
      }
      .width('100%')
      .height(56)
      .alignItems(VerticalAlign.Center)

      Scroll() {
        Column() {
          Text('方式一：在浏览器登录 music.163.com，打开开发者工具或使用抓包工具，复制请求头里的 Cookie 整串。')
            .fontSize(13)
            .fontColor('#6F5D64')
            .lineHeight(20)
            .width('100%')
          Text('方式二：直接粘贴包含 MUSIC_U 的片段，例如 MUSIC_U=xxxx; __csrf=yyyy。')
            .fontSize(13)
            .fontColor('#6F5D64')
            .lineHeight(20)
            .width('100%')
            .margin({ top: 10 })
          Text('Cookie 只保存在本机，用于向网易云接口表明登录状态。')
            .fontSize(12)
            .fontColor('#B08B99')
            .width('100%')
            .margin({ top: 10 })

          TextArea({ placeholder: '在此粘贴 Cookie', text: this.cookieText })
            .width('100%')
            .height(180)
            .fontSize(13)
            .fontColor('#2B2226')
            .placeholderColor('#B5A6AC')
            .backgroundColor('#FFFFFF')
            .borderRadius(14)
            .padding(12)
            .margin({ top: 18 })
            .onChange((value: string) => {
              this.cookieText = value;
            })

          Button(this.saving ? '保存中…' : '保存')
            .width('100%')
            .height(44)
            .fontSize(15)
            .fontColor(Color.White)
            .backgroundColor('#E4557A')
            .borderRadius(22)
            .margin({ top: 20 })
            .enabled(!this.saving)
            .onClick(() => {
              this.save();
            })

          if (this.cookieText.length > 0) {
            Button('清除登录信息')
              .width('100%')
              .height(44)
              .fontSize(14)
              .fontColor('#D9534F')
              .backgroundColor('#FFFFFF')
              .borderRadius(22)
              .margin({ top: 12 })
              .onClick(() => {
                this.clear();
              })
          }
        }
        .width('100%')
        .padding({ left: 18, right: 18, top: 8, bottom: 24 })
        .alignItems(HorizontalAlign.Start)
      }
      .layoutWeight(1)
      .width('100%')
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FFF7FB')
  }
}

