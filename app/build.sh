#!/bin/zsh
# 编译并安装到 ~/Applications。更新字典数据后重新执行即可。
set -e
src=${0:A:h}; tmp=$(mktemp -d); app="$tmp/小鹤辅码字典.app"; dest="$HOME/Applications/小鹤辅码字典.app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources/web" "$tmp/i.iconset"
swiftc -O -swift-version 5 "$src/main.swift" -o "$app/Contents/MacOS/FuzhuDict"
swiftc -swift-version 5 "$src/icon.swift" -o "$tmp/icon" && "$tmp/icon" "$tmp/i.iconset"
iconutil -c icns "$tmp/i.iconset" -o "$app/Contents/Resources/icon.icns"
cp "$src/../dict/index.html" "$src/../dict/data.js" "$app/Contents/Resources/web/"
cat > "$app/Contents/Info.plist" <<'P'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>local.fuzhu-dict</string>
<key>CFBundleName</key><string>小鹤辅码字典</string>
<key>CFBundleExecutable</key><string>FuzhuDict</string>
<key>CFBundleIconFile</key><string>icon</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>1.0</string>
<key>CFBundleVersion</key><string>1</string>
<key>CFBundleDevelopmentRegion</key><string>zh_CN</string>
<key>LSMinimumSystemVersion</key><string>13.0</string>
<key>LSUIElement</key><true/>
</dict></plist>
P
codesign --force -s - "$app"
pkill -x FuzhuDict || true
rm -rf "$dest"; mv "$app" "$dest"; rm -rf "$tmp"
echo "已安装：$dest"
