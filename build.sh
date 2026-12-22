#!/bin/bash
# Downer 自包含打包脚本（原生 arm64）
# 构建时从本机 env/engine/Homebrew 取组件，改成包内相对路径并 ad-hoc 签名；
# 打包后的 Downer.app 运行时不依赖 Homebrew、源码目录或用户环境。
set -eu
cd "$(dirname "$0")"
APP="Downer.app"
C="$APP/Contents"
RES="$C/Resources"
mkdir -p "$C/MacOS" "$RES/ui" "$RES/bin" "$RES/lib" "$RES/runtime" "$RES/site-packages"

# --- 应用代码与界面 ---
# 内置浏览器 Cookie 在运行时从本机 WKWebView 存储解析，不打包任何凭据。
cp main.py "$RES/"
cp ui/*.qml "$RES/ui/"
# Remove stale duplicate from incremental builds; in-app images read icon.icns.
rm -f "$RES/ui/Downer.png"
ditto reference/image "$RES/ui/image"
# 图标：随源码提供 Downer 专用图标，干净构建也会使用它。
install -m 644 assets/downer-app-icon.icns "$RES/icon.icns"
# Native Icon Composer asset; keep the original icon.icns for unchanged in-app illustrations.
ASSET_PARTIAL="$(mktemp /tmp/downer-icon-partial.XXXXXX)"
xcrun actool assets/AppIcon.icon --compile "$RES" --platform macosx --minimum-deployment-target 13.0 --app-icon AppIcon --output-partial-info-plist "$ASSET_PARTIAL" --output-format human-readable-text --notices --warnings
/usr/libexec/PlistBuddy -c 'Print :CFBundleIconName' "$ASSET_PARTIAL" | grep -qx AppIcon
rm -f "$ASSET_PARTIAL"

# --- Python 运行时（应用 3.15 / 引擎 3.14）---
PY315_SRC="$(brew --prefix python@3.15)/Frameworks/Python.framework/Versions/3.15"
PY314_SRC="$(brew --prefix python@3.14)/Frameworks/Python.framework/Versions/3.14"
rm -rf "$RES/runtime/python3.15" "$RES/runtime/python3.14"
ditto "$PY315_SRC" "$RES/runtime/python3.15"
ditto "$PY314_SRC" "$RES/runtime/python3.14"

# --- PySide6 与 yt-dlp 引擎包 ---
rm -rf "$RES/site-packages/PySide6" "$RES/site-packages/shiboken6" "$RES/engine-site-packages"
ditto env/lib/python3.15/site-packages/PySide6 "$RES/site-packages/PySide6"
ditto env/lib/python3.15/site-packages/shiboken6 "$RES/site-packages/shiboken6"
ditto engine/lib/python3.14/site-packages "$RES/engine-site-packages"

# --- PO Token provider（bgutil 2.0.2，script 模式 + 包内 deno，GPL-3.0）---
# 源码 vendored 在 pot-provider/（server + plugin + LICENSE），打包时同步进包；
# 只装 script 插件，不装 http 插件，避免无 server 时的探测延迟。
rm -rf "$RES/pot-provider"
mkdir -p "$RES/pot-provider" "$RES/engine-site-packages/yt_dlp_plugins/extractor"
ditto pot-provider/server "$RES/pot-provider/server"
cp pot-provider/LICENSE "$RES/pot-provider/LICENSE"
cp pot-provider/plugin/yt_dlp_plugins/extractor/getpot_bgutil.py \
   pot-provider/plugin/yt_dlp_plugins/extractor/getpot_bgutil_script.py \
   "$RES/engine-site-packages/yt_dlp_plugins/extractor/"

# --- curl_cffi TLS 指纹模拟（yt-dlp pin-curl-cffi: curl-cffi 0.17.0 + cffi 2.1.1 + pycparser 3.12）---
# wheel vendored 在 vendor/curl-cffi/（macosx arm64），打包时解进引擎包；
# main.py 对 Bilibili/Vimeo/Rumble 启用 --impersonate chrome，YouTube 不启用。
for whl in vendor/curl-cffi/*.whl; do
  python3 -m zipfile -e "$whl" "$RES/engine-site-packages"
done
chmod +x "$RES/engine-site-packages/curl_cffi/"*.so "$RES/engine-site-packages/_cffi_backend"*.so 2>/dev/null || true

# --- deno / ffmpeg / ffprobe 及依赖库 ---
cp "$(brew --prefix deno)/bin/deno" "$RES/bin/deno"
FF_PREFIX="$(brew --prefix ffmpeg)"
cp "$FF_PREFIX/bin/ffmpeg" "$FF_PREFIX/bin/ffprobe" "$RES/bin/"
for lib in \
  "$FF_PREFIX/lib/libavcodec.62.dylib" "$FF_PREFIX/lib/libavdevice.62.dylib" \
  "$FF_PREFIX/lib/libavfilter.11.dylib" "$FF_PREFIX/lib/libavformat.62.dylib" \
  "$FF_PREFIX/lib/libavutil.60.dylib" "$FF_PREFIX/lib/libswresample.6.dylib" \
  "$FF_PREFIX/lib/libswscale.9.dylib" \
  "$(brew --prefix libvmaf)/lib/libvmaf.3.dylib" \
  "$(brew --prefix openssl@3)/lib/libssl.3.dylib" \
  "$(brew --prefix openssl@3)/lib/libcrypto.3.dylib" \
  "$(brew --prefix openssl@4)/lib/libssl.4.dylib" \
  "$(brew --prefix openssl@4)/lib/libcrypto.4.dylib" \
  "$(brew --prefix libvpx)/lib/libvpx.12.dylib" \
  "$(brew --prefix dav1d)/lib/libdav1d.7.dylib" \
  "$(brew --prefix lame)/lib/libmp3lame.0.dylib" \
  "$(brew --prefix mpg123)/lib/libmpg123.0.dylib" \
  "$(brew --prefix opus)/lib/libopus.0.dylib" \
  "$(brew --prefix svt-av1)/lib/libSvtAv1Enc.4.dylib" \
  "$(brew --prefix x264)/lib/libx264.165.dylib" \
  "$(brew --prefix x265)/lib/libx265.216.dylib" \
  "$(brew --prefix sqlite)/lib/libsqlite3.0.dylib" \
  "$(brew --prefix mpdecimal)/lib/libmpdec.4.dylib" \
  "$(brew --prefix xz)/lib/liblzma.5.dylib" \
  "$(brew --prefix zstd)/lib/libzstd.1.dylib"; do
  cp -L "$lib" "$RES/lib/$(basename "$lib")"
done
chmod -R u+w "$RES/bin" "$RES/lib" "$RES/runtime"

# --- 把 Homebrew 绝对路径改成包内相对路径 ---
patch_homebrew_deps() { # $1=文件 $2=相对 lib 的 @loader_path 前缀
  otool -L "$1" | awk 'NR>1{print $1}' | grep '^/opt/homebrew/' | while read -r dep; do
    install_name_tool -change "$dep" "$2/$(basename "$dep")" "$1"
  done
}
for f in "$RES/bin/ffmpeg" "$RES/bin/ffprobe"; do
  patch_homebrew_deps "$f" "@rpath"
  install_name_tool -add_rpath "@loader_path/../lib" "$f" 2>/dev/null || true
done
for f in "$RES/lib"/*.dylib; do
  patch_homebrew_deps "$f" "@rpath"
  install_name_tool -id "@rpath/$(basename "$f")" "$f"
  install_name_tool -add_rpath "@loader_path" "$f" 2>/dev/null || true
done
for v in 3.15 3.14; do
  rt="$RES/runtime/python$v"
  dep="$(otool -L "$rt/bin/python$v" | awk 'NR>1{print $1}' | grep '^/opt/homebrew/' | head -1)"
  [ -n "$dep" ] && install_name_tool -change "$dep" "@executable_path/../Python" "$rt/bin/python$v"
  install_name_tool -id "@loader_path/Python" "$rt/Python"
  for f in "$rt/lib/python$v/lib-dynload"/*.so; do
    patch_homebrew_deps "$f" "@loader_path/../../../../../lib"
  done
done

# --- 启动器（原生 arm64，只用包内组件）---
clang -arch arm64 -mmacosx-version-min=13.0 -O2 launcher.c "$RES/runtime/python3.15/Python" -o "$C/MacOS/Downer"
install_name_tool -change "@loader_path/Python" "@executable_path/../Resources/runtime/python3.15/Python" "$C/MacOS/Downer"
chmod +x "$C/MacOS/Downer" "$RES/bin/deno" "$RES/bin/ffmpeg" "$RES/bin/ffprobe"

cat > "$C/Info.plist" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
<key>CFBundleExecutable</key><string>Downer</string>
<key>CFBundleName</key><string>Downer</string>
<key>CFBundleIdentifier</key><string>cn.yohal.DownerQt</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleIconFile</key><string>AppIcon</string>
<key>CFBundleIconName</key><string>AppIcon</string>
<key>CFBundleShortVersionString</key><string>3.2.0</string>
<key>CFBundleVersion</key><string>8</string>
<key>NSHighResolutionCapable</key><true/>
<key>LSMinimumSystemVersion</key><string>13.0</string>
</dict></plist>
EOF

# --- ad-hoc 签名（非开发者签名、未公证；分发到其他 Mac 会被 Gatekeeper 拦截，需右键打开或自行签名公证）---
find "$RES/bin" "$RES/lib" "$RES/runtime" "$RES/site-packages" "$RES/engine-site-packages" \
  -type f \( -name '*.dylib' -o -name '*.so' -o -perm -111 \) -exec codesign -fs - {} + 2>/dev/null || true
codesign -fs - "$APP"
codesign --verify --strict "$APP" || echo "警告: codesign verify 未通过" >&2
echo "打包完成: $APP ($(du -sh "$APP" | cut -f1))"
