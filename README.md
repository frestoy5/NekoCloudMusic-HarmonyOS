# YuefanBox · NekoCloudMusic HarmonyOS

<img src="AppScope/resources/base/media/app_icon.png" width="128" alt="YuefanBox icon" />

由 [NekoCloudMusic](https://github.com/frestoy5/NekoCloudMusic)（Android / Kotlin / Compose，
应用名 YuefanBox）**源码级改写**的 HarmonyOS 原生应用：ArkTS + ArkUI + Stage 模型，
目标 API 12（OpenHarmony 5.0.0）。

> 这不是 APK 套壳或改名。Android 版约 9.6 万行 Kotlin，本仓库是第一个可编译的
> 鸿蒙原生版本，先把「网易云搜索 + 歌单 + 播放 + 歌词 + 收藏」这条主链路跑通。

## 当前功能（v1.0.1）

- 首页：推荐歌单、新歌速递
- 搜索：歌曲搜索（分页加载）、热门搜索
- 歌单：歌单详情，按 `trackIds` 批量补全曲目（最多加载前 500 首）
- 播放：用 `AVPlayer` 播放，支持播放/暂停、上一首/下一首、进度拖动、
  顺序 / 单曲 / 随机三种模式，以及播放队列面板
- 歌词：LRC 解析、中文翻译合并、逐行高亮并自动滚动
- 账号：导入 / 清除网易云 Cookie，显示当前昵称与头像、账号歌单
- 收藏：本机「我喜欢的音乐」，通过 Preferences 持久化
- 后台播放：AVSession 媒体控制 + 长时任务（AUDIO_PLAYBACK）
- 设置：播放音质（标准 / 较高 / 高品质）、后台播放开关、清除本机收藏、GitHub 源码入口
- UI：参考 HarmonyOS 系统音乐应用重做——浅灰底、白色大圆角卡片、黑色选中胶囊、
  红色强调色、浮层玻璃迷你播放条 / 底部导航、全屏播放页

## 界面与图标

- 首页采用大标题 + 搜索胶囊 + 彩色推荐封面卡 + 可切换的「精选 / 歌单 / 新歌 / 热搜」胶囊；
  歌曲列表为封面 + 标题 + 标签 + 歌手 + 收藏的卡片行。
- 迷你播放条与底部导航是浮动的半透明玻璃层，叠加在滚动内容之上；播放页带封面模糊背景、
  可切换歌词、进度条和播放队列底部弹层。
- 图标使用 Google Material Design Icons（Rounded）的 SVG，按主题色统一着色；
  许可与来源见 `THIRD_PARTY_NOTICES.md`。

## 尚未迁移

- 其它音源：咪咕、酷我、酷狗、QQ 音乐、B 站、YouTube
- 一起听、自定义 LX / MusicFree 音源、投屏、下载、本地扫描
- 音效 / 均衡器、悬浮歌词、主题与应用图标、灵动岛等 Android 专属能力

现有 Android 版的功能清单很长，欢迎按需提 Issue / PR，一起把剩余部分补上。

## 构建

需要：

- Node.js 18+
- OpenHarmony 5.0.0 SDK（API 12，5.0.0.71），Linux x64 或 macOS 均可
- JDK 17（仅签名时需要）

1. 下载并解压 SDK（约 2.7 GB）：

   ```bash
   curl -fL -O https://repo.huaweicloud.com/openharmony/os/5.0.0-Release/ohos-sdk-windows_linux-public.tar.gz
   tar -xzf ohos-sdk-windows_linux-public.tar.gz --wildcards 'linux/*'
   cd linux
   for z in ets-linux-x64-*.zip js-linux-x64-*.zip toolchains-linux-x64-*.zip \
            native-linux-x64-*.zip previewer-linux-x64-*.zip; do
     unzip -q -o "$z" -d "$HOME/ohos-sdk"
   done
   ```

2. 组装 hvigor 5.x 期望的目录结构（按 API 版本存放组件）：

   ```bash
   mkdir -p "$HOME/ohos-sdk-layout/12"
   for d in ets js toolchains native previewer; do
     ln -sfn "$HOME/ohos-sdk/$d" "$HOME/ohos-sdk-layout/12/$d"
   done
   export OHOS_BASE_SDK_HOME="$HOME/ohos-sdk-layout"
   ```

   如果遇到 x64 工具在 ARM 机器上无法运行，可以用 `qemu-x86_64-static` 包装
   `es2abc`、`restool` 等可执行文件；GitHub Actions 的 x64 runner 不需要这一步。

3. 安装 hvigor 并构建：

   ```bash
   npm ci
   ./hvigorw --mode module \
     -p product=default -p buildMode=release assembleHap --no-daemon
   ```

   `hvigorw` 只是把参数转发给 `node_modules` 里安装好的 hvigor；也可以直接用
   `node node_modules/@ohos/hvigor/bin/hvigor.js ...`。

   产物：`entry/build/default/outputs/default/entry-default-unsigned.hap`

4. 签名后才能装到鸿蒙真机。CI 产出和本地默认构建都是**未签名 HAP**：

   - HarmonyOS NEXT 真机：用 DevEco Studio 打开工程，配置华为账号 Auto Sign
     或自己的 release profile 后重新签名；第三方无法替别人完成这一步。
   - OpenHarmony 设备 / 模拟器：可以使用 SDK 的
     `toolchains/lib/OpenHarmony.p12` 测试密钥自签。

GitHub Actions 会自动构建并上传 HAP；推送 `v*` tag 时会创建 Release 并附加 HAP。

## 安装

未签名 HAP 不能直接安装到 HarmonyOS NEXT。请在有签名的环境里重签，或把本工程
导入 DevEco Studio 配置签名。开发者本人目前没有 HarmonyOS 真机，v1.0.1 只验证了
ArkTS 编译和 HAP 打包，运行时行为欢迎在真机反馈 Issue。

## 目录

```text
AppScope/                         应用级配置与图标
entry/
  src/main/ets/
    entryability/EntryAbility.ets 入口 Ability
    pages/                        Index、播放页、歌单页、Cookie 页、设置页
    components/                   标签页、歌曲行、迷你播放条等
    player/PlayerController.ets   AVPlayer 与播放队列
    net/NeteaseApi.ets            网易云公开接口
    store/AppStore.ets            Cookie / 收藏的持久化
    theme/Theme.ets               配色与版本信息
    util/                         时长格式化、LRC 解析
  src/main/resources/             资源
build-profile.json5               SDK 与产品配置
```

## 实现说明

- 网易云接口使用原项目里验证过的公开 API 路径（`/api/cloudsearch/pc`、
  `/api/v6/playlist/detail`、`/api/v3/song/detail`、`/api/song/enhance/player/url`、
  `/api/song/lyric` 等），v1 不引入 WEAPI / EAPI 加密。
- 播放直接使用系统 `AVPlayer`，音频 URL 会把 `http://` 换成 `https://` 以适配默认网络策略。
- Cookie 只保存在本机 Preferences，不会上传到任何第三方。
- 播放音质、后台播放开关和收藏都保存在本机 Preferences。

## 致谢与许可

- 上游 Android 项目：[frestoy5/NekoCloudMusic](https://github.com/frestoy5/NekoCloudMusic)
- 上游项目里的网易云接口、加密与部分播放器实现参考了
  [NeriPlayer](https://github.com/cwuom/NeriPlayer) 及其 fork（GPL-3.0）：
  https://github.com/cwuom/NeriPlayer
- 界面图标来自 [Material Design Icons](https://github.com/google/material-design-icons)
  （Apache-2.0），见 [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)。
- 本项目以 **GPL-3.0** 发布，见 [LICENSE](LICENSE)。

## 免责声明

音乐内容来自网易云音乐的公开接口，本项目与网易云音乐没有任何关联。
仅供学习、研究与个人使用，请勿用于商业分发；请支持正版音乐。
