# Downer

Downer 是一款原生 Apple Silicon（arm64）macOS 视频/音频下载应用，基于 PySide6/QML 界面与 yt-dlp 下载引擎。当前版本 **1.0.1**。

## 功能

- **粘贴链接下载**：粘贴视频链接即可加入下载队列。
- **智能模式**（默认开启）：开启后粘贴链接立即开始下载，无需二次确认。
- **内置浏览器**：在应用内打开站点页面浏览，并可直接下载当前页。
- **下载列表**：查看进度、状态，支持继续、暂停、清除已完成记录。
- **格式与质量选择**：视频（MP4 等）/音频（M4A 等）、清晰度、码率、字幕、限速、保存目录均可设置。
- **自包含打包**：应用包内含 Python 运行时、yt-dlp、deno、ffmpeg 等组件，目标机器无需安装 Homebrew。

## 已验证可下载的站点

YouTube、SoundCloud、Facebook、TikTok、Twitch、Dailymotion、Rumble、Bilibili。

其中 **Bilibili、Vimeo 需要先在应用内置浏览器内登录**对应站点，下载时会自动使用内置浏览器的登录态；未登录时应用会提示先登录再下载。登录态仅保存在本机，不会上传。

## 构建

构建环境为 Apple Silicon Mac，需要 Homebrew 提供 Python 3.15/3.14、deno、ffmpeg 等组件，以及本地 `env/`（PySide6）与 `engine/`（yt-dlp）虚拟环境。准备好后执行：

```bash
bash build.sh
```

脚本会组装自包含的 `Downer.app`（ad-hoc 签名）。界面图标资源（`reference/image`）未随仓库分发，构建前请放入自有图标资源。

第三方组件：

- [yt-dlp](https://github.com/yt-dlp/yt-dlp) 下载引擎
- [bgutil-ytdlp-pot-provider](https://github.com/Brainicism/bgutil-ytdlp-pot-provider)（GPL-3.0，源码 vendored 在 `pot-provider/`，含 LICENSE）
- curl_cffi（TLS 指纹模拟，wheel 放在 `vendor/curl-cffi/`，未随仓库分发时请按 build.sh 注释自行下载对应版本）

## 已知限制

- 应用仅 ad-hoc 签名、**未公证**；拷贝到其他 Mac 会被 Gatekeeper 拦截，需右键打开或自行签名公证。
- Vimeo 需在内置浏览器登录后才能下载。
- Naver.tv 服务已停服，首页入口暂保留但无法下载。
- yt-dlp 与 PO Token 组件无自动更新机制，版本固定在包内。
- 请仅下载你有权保存的内容，并遵守各站点服务条款。

## 联系

联系客服：[7796050@gmail.com](mailto:7796050@gmail.com)
