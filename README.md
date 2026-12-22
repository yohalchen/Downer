<p align="center"><img src="docs/downer-app-icon.png" width="108" height="108" alt="Downer 应用图标"></p>

# Downer 3.2.0 · Build 8

Downer 是为 Apple Silicon Mac 设计的视频与音频下载工具。在首页左侧选好格式和质量，点击中央的「粘贴链接」即可开始下载。右侧圆环显示已完成任务占全部任务的比例。

[官网介绍](https://yohal.cn/software/downer) · macOS 13 及以上 · Apple Silicon（arm64）· 本仓库提供源码

[![Downer 3.2.0 首页，左侧选择输出格式，中间粘贴链接，右侧查看下载概览，下方打开常用站点](docs/downer-home-3.2.0.png)](docs/downer-home-3.2.0.png)

## 从链接到本地文件

- **单条下载**　复制链接后点击「粘贴链接」。智能模式默认开启，关闭后可以先检查设置再确认下载。
- **批量添加**　点击「手动输入或批量添加」，每行粘贴一个链接。下载整个播放列表可在偏好设置中单独开启。
- **选择输出**　视频支持 MP4、MKV 或自动选择，可指定分辨率。音频可选 M4A、MP3、OPUS、FLAC 和 WAV。实际可用质量取决于来源。
- **浏览站点**　从首页的站点图标进入内置浏览器，也可以输入网址或搜索 YouTube。打开目标页面后点击「下载此页」。
- **管理任务**　按进行中、已完成、已暂停或失败筛选。可以暂停、继续、重试、播放，或在访达中定位文件。清除已完成记录会保留下载文件。

## 常用快捷键

| 快捷键 | 操作 |
| --- | --- |
| ⌘ ⇧ V | 粘贴链接 |
| ⌘ J | 切换下载列表 |
| ⌘ , | 打开偏好设置，调整字幕、限速和保存目录 |

## 构建

界面使用 PySide6 和 Qt Quick，下载引擎为 [yt-dlp](https://github.com/yt-dlp/yt-dlp)。请在 Apple Silicon Mac 上准备以下依赖。

1. 安装 Xcode 26 或更新版本（用于编译 Icon Composer 图标），并用 Homebrew 准备 Python 3.15、Python 3.14、Deno 和 FFmpeg。动态库版本需与 [build.sh](build.sh) 中的路径匹配。
2. 准备 Python 3.15 环境 `env/`（PySide6 6.12）与 Python 3.14 环境 `engine/`（yt-dlp）。
3. 将适配 macOS arm64 和引擎 Python 版本的 curl-cffi、cffi、pycparser wheel 放入 `vendor/curl-cffi/`。版本见构建脚本。
4. 原生图标（`assets/AppIcon.icon`）与应用内图标资源已经包含在仓库中。第三方站点图标需自行准备，按 [Main.qml](ui/Main.qml) 中的站点标识命名为 `<标识>-icon.svg`，放在 `reference/image/` 下。

在仓库根目录执行以下命令。

```bash
bash build.sh
```

构建脚本会组装自包含的 `Downer.app`。应用内置运行环境、下载引擎和媒体处理工具，运行时无需 Homebrew。仓库中的 [bgutil-ytdlp-pot-provider](https://github.com/Brainicism/bgutil-ytdlp-pot-provider) 保留了 [GPL-3.0 许可证](pot-provider/LICENSE)。

## Build 8 更新

- 使用 macOS 原生 Icon Composer 图标，移除系统额外灰色底板，统一 Finder 和 Dock 的外观。
- 原生启动器在 Downer 进程内加载 Python 运行时，不再覆盖 Dock 图标。
- 界面内的品牌图片读取原有图标资源，不再依赖重复的 Qt PNG 文件。

## 使用说明

- 当前构建采用本地临时签名，尚未通过 Apple 公证。此版本未发布预编译安装包。
- 站点入口不保证所有内容均可下载。Bilibili、Vimeo 如需登录，请在内置浏览器中登录对应站点。登录信息保存在本机，下载时用于向对应站点发起请求。
- 请仅保存你有权下载的内容，并遵守站点服务条款。

[联系开发者](mailto:7796050@gmail.com)
