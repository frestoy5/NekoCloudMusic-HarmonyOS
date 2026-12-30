import { AppStore } from '../store/AppStore';
import { NeteaseApi } from '../net/NeteaseApi';
import { UserInfo } from '../model/Models';
import { promptAction } from '@kit.ArkUI';
import { AppColors } from '../theme/Theme';
import { CircleIconButton } from '../components/CircleIconButton';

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
          .fontSize(13)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppColors.text)
      }
      .width(26)
      .height(26)
      .borderRadius(13)
      .backgroundColor(AppColors.surfaceAlt)
      .justifyContent(FlexAlign.Center)
      .alignItems(VerticalAlign.Center)
      Text(text)
        .fontSize(14)
        .fontColor(AppColors.text)
        .lineHeight(21)
        .layoutWeight(1)
        .margin({ left: 10 })
    }
    .width('100%')
    .margin({ top: 12 })
    .alignItems(VerticalAlign.Top)
  }

  build() {
    Column() {
      Row() {
        Text('导入 Cookie')
          .fontSize(30)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppColors.text)
        Blank()
        CircleIconButton({
          icon: $r('app.media.ic_close'),
          bgColor: '#E6FFFFFF',
          buttonSize: 42,
          iconSize: 22,
          onTap: () => {
            this.onClose();
          }
        })
      }
      .width('100%')
      .padding({ left: 20, right: 16, top: 18, bottom: 8 })
      .alignItems(VerticalAlign.Center)

      Scroll() {
        Column() {
          Row() {
            Row() {
              Image($r('app.media.ic_key'))
                .width(24)
                .height(24)
                .fillColor(AppColors.primary)
            }
            .width(48)
            .height(48)
            .borderRadius(24)
            .backgroundColor(AppColors.primarySoft)
            .justifyContent(FlexAlign.Center)
            .alignItems(VerticalAlign.Center)
            Column() {
              Text('网易云账号')
                .fontSize(17)
                .fontWeight(FontWeight.Bold)
                .fontColor(AppColors.text)
              Text('导入 Cookie 后可同步账号歌单与会员音质')
                .fontSize(13)
                .fontColor(AppColors.textSecondary)
                .margin({ top: 4 })
            }
            .layoutWeight(1)
            .margin({ left: 12 })
            .alignItems(HorizontalAlign.Start)
          }
          .width('100%')
          .padding(18)
          .backgroundColor(AppColors.surface)
          .borderRadius(24)
          .alignItems(VerticalAlign.Center)

          Column() {
            Text('获取方式')
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor(AppColors.text)
              .width('100%')
            this.Step(1, '在浏览器登录 music.163.com。')
            this.Step(2, '打开开发者工具（或抓包工具），找到请求头里的 Cookie。')
            this.Step(3, '复制整串 Cookie，粘贴到下方。至少需要包含 MUSIC_U。')
          }
          .width('100%')
          .padding(18)
          .backgroundColor(AppColors.surface)
          .borderRadius(24)
          .margin({ top: 16 })
          .alignItems(HorizontalAlign.Start)

          Column() {
            Text('Cookie')
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor(AppColors.text)
              .width('100%')
            TextArea({ placeholder: '在此粘贴 Cookie', text: this.cookieText })
              .width('100%')
              .height(160)
              .fontSize(13)
              .fontColor(AppColors.text)
              .placeholderColor(AppColors.textMuted)
              .backgroundColor(AppColors.bg)
              .borderRadius(16)
              .padding(12)
              .margin({ top: 10 })
              .onChange((value: string) => {
                this.cookieText = value;
              })
          }
          .width('100%')
          .padding(18)
          .backgroundColor(AppColors.surface)
          .borderRadius(24)
          .margin({ top: 16 })
          .alignItems(HorizontalAlign.Start)

          Button(this.saving ? '保存中…' : '保存')
            .width('100%')
            .height(48)
            .fontSize(16)
            .fontColor('#FFFFFF')
            .backgroundColor(AppColors.primary)
            .borderRadius(24)
            .margin({ top: 20 })
            .enabled(!this.saving)
            .onClick(() => {
              this.save();
            })

          if (this.cookieText.length > 0) {
            Button('清除登录信息')
              .width('100%')
              .height(48)
              .fontSize(15)
              .fontColor(AppColors.danger)
              .backgroundColor(AppColors.surface)
              .borderRadius(24)
              .margin({ top: 12 })
              .onClick(() => {
                this.clear();
              })
          }

          Text('Cookie 只保存在本机，用于向网易云接口表明登录状态，不会上传到任何第三方服务器。')
            .fontSize(12)
            .fontColor(AppColors.textMuted)
            .lineHeight(18)
            .width('100%')
            .margin({ top: 18 })
        }
        .width('100%')
        .padding({ left: 20, right: 20, top: 8, bottom: 30 })
        .alignItems(HorizontalAlign.Start)
      }
      .layoutWeight(1)
      .width('100%')
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppColors.bg)
  }
}

