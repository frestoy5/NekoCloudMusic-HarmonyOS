# NekoMusicA · HarmonyOS

<img src="AppScope/resources/base/media/app_icon.png" width="128" alt="YuefanBox icon" />

由 [NekoCloudMusic](https://github.com/frestoy5/NekoCloudMusic)（Android / Kotlin / Compose，
应用名 YuefanBox）**源码级改写**的 HarmonyOS 原生应用：ArkTS + ArkUI + Stage 模型，
目标 API 12（OpenHarmony 5.0.0）。

> 这不是 APK 套壳或改名。Android 版约 9.6 万行 Kotlin，本仓库是第一个可编译的
> 鸿蒙原生版本，先把「网易云搜索 + 歌单 + 播放 + 歌词 + 收藏」这条主链路跑通。

## 当前功能（v1.0.8）

- 首页：热门搜索、热门榜单、新歌速递、推荐歌单；推荐歌单支持「换一批」
- 搜索：聚合搜索（网易云 / QQ 音乐 / 酷我），按源筛选、分页加载、搜索历史、热门搜索
- 歌单：歌单详情，按 `trackIds` 批量补全曲目（最多加载前 500 首）
- 播放：用 `AVPlayer` 播放，支持播放/暂停、上一首/下一首、进度拖动、
  顺序 / 单曲 / 随机三种模式，以及播放队列面板
- 歌词：LRC 解析、中文翻译合并、逐行高亮并自动滚动
- 账号：设置页进入账号中心；网易云导入 Cookie，QQ / 酷我 / 酷狗 / B 站 / YouTube 应用内网页登录
- 曲库：最近 / 本地收藏 / 网易云 / QQ 音乐 / 酷我，各源账号歌单
- 收藏：本机「我喜欢的音乐」，通过 Preferences 持久化
- 后台播放：AVSession 媒体控制 + 长时任务（AUDIO_PLAYBACK）
- 设置：主题（跟随系统 / 浅色 / 深色）、播放音质、后台播放开关、清除本机收藏、GitHub 源码入口
- UI：按 Android 版 MD3E 配色与组件重做——蓝色主色、浅灰底、白卡、官方系统符号图标、
  悬浮玻璃迷你播放条与底栏、深色模糊封面歌词播放页
- 动效：页面 / 弹层弹簧转场、底栏与标签页切换动画、卡片与圆钮按压反馈、
  系统符号形变（播放/暂停、收藏）、播放页封面呼吸与歌词淡入、主题切换动画
- 修复手机上 UI 被放大截断的问题：窗口 vp 换算改用 px / densityPixels
  （之前误用 160 dpi 常数，把手机判成宽屏、内容列被压到 720vp 导致胶囊和卡片错位）；
  分类胶囊改为横滑、卡片尺寸回正
- 首页按华为音乐/lxmusic 版式重排：标题栏下「精选 / 歌单 / 新歌 / 热搜」黑色选中胶囊、
  推荐歌曲大封面卡（底部压暗 + 左下白字 + 右下白色圆播放钮，一屏露两张半）
- 视觉对齐 lxmusic-harmony：颜色 token 逐值一致（浅灰 #F1F1F2 / 白卡 / 洛雪红 #E33B3B）、
  字号档一致（29/17/16.5/12.5/10.5）、顶栏圆钮「10% 白 + 1vp 白描边、无阴影」配方、
  设置页改成「登录卡 + 分组行卡（图标淡圆底 + 右箭头 + stateStyles 按压）」结构、
  迷你播放条封面加进度环、播放页封面/歌词改 Swiper 左右翻页
- UI 基建（参考 lxmusic-harmony 移植）：统一 EmptyState 空态组件、
  播放队列改系统 bindSheet 半模态（拖动条 / 关闭钮 / 半-全屏吸附由系统提供）、
  封面预解位图缓存（半模态与频繁重建容器里不再黑闪）、
  长按进多选的全局会话（工具条顶掉迷你播放条，红字主操作）、
  宽屏（≥600vp）内容列收窄到 720vp 居中
- 导航：按 Android 版 A3.7.1 改成四底栏「首页 / 搜索 / 曲库 / 设置」，
  首页和曲库顶部是搜索栏；番剧、动态、直播等 Android 已删除的入口不再出现

## 界面与图标

- 页面大标题、分区标题、封面卡、歌曲行、胶囊分段、设置分组、玻璃底栏 / 迷你栏，
  以及播放页的深色模糊封面 + 歌词版式，都参考了 lxmusic-harmony 的实现方式。
- 图标全部使用 HarmonyOS 官方符号图标（`SymbolGlyph` + `sys.symbol.*`），
  不再使用 emoji、杂项符号或自绘 SVG 图标。
- 颜色和字号走资源 token：`resources/base/element/color.json` 是亮色，
  `resources/dark/element/color.json` 是深色，跟随系统切换。
- 当前工程编译在 OpenHarmony API 12。lxmusic-harmony 使用的 HDS 组件
  （`HdsTabs`、系统材质等）和 API 20+ 光效无法在 API 12 上编译，
  所以玻璃层用 `backgroundBlurStyle` + 半透明 token 自绘兜底，布局和配色保持一致。

## 尚未迁移

- 番剧（按需求不移植）
- B 站动态 / 直播（动态页目前是 UI 占位，数据尚未接入）
- 酷狗 / B 站 / YouTube 的搜索与取链尚未接入（酷狗需要签名与设备注册，B 站 / YouTube 需要各自的解析）
- 下载、WebDAV、洛雪同步、自定义音源、音效、一起听、外挂歌词、B 站视频 / UP / 评论 / MV 尚未接入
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
导入 DevEco Studio 配置签名。开发者本人目前没有 HarmonyOS 真机，v1.0.8 只验证了
ArkTS 编译和 HAP 打包，运行时行为欢迎在真机反馈 Issue。

## 目录

```text
AppScope/                         应用级配置与图标
entry/
  src/main/ets/
    entryability/EntryAbility.ets 入口 Ability
    pages/                        Index、搜索页、账号中心、播放页、歌单页、Cookie 页、设置页
    components/                   首页 / 动态 / 历史标签页、歌曲行、封面卡、迷你播放条等
    player/PlayerController.ets   AVPlayer 与播放队列
    net/NeteaseApi.ets            网易云公开接口
    store/AppStore.ets            Cookie / 收藏的持久化
    theme/Theme.ets               颜色 token、字号、版本信息
    theme/Icons.ets               系统符号图标表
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
- 播放音质、后台播放开关、收藏、最近播放和 Cookie 都保存在本机 Preferences。
- 最近播放和历史库风格参考了 Android 版的 Library：歌曲行、来源标签、空态。

## 致谢与许可

- 上游 Android 项目：[frestoy5/NekoCloudMusic](https://github.com/frestoy5/NekoCloudMusic)
- 上游项目里的网易云接口、加密与部分播放器实现参考了
  [NeriPlayer](https://github.com/cwuom/NeriPlayer) 及其 fork（GPL-3.0）：
  https://github.com/cwuom/NeriPlayer
- 界面设计参考了 [lxmusic-harmony](https://github.com/Adamaik/lxmusic-harmony)
  （Apache-2.0，Copyright 2026 Adamaik）：颜色 token、字号体系、系统符号图标用法、
  玻璃层与底部栏 / 迷你栏 / 设置页等组件结构。详见
  [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)。
- 本项目以 **GPL-3.0** 发布，见 [LICENSE](LICENSE)。

## 免责声明

音乐内容来自网易云音乐的公开接口，本项目与网易云音乐没有任何关联。
仅供学习、研究与个人使用，请勿用于商业分发；请支持正版音乐。
