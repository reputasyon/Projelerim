#!/bin/zsh
set -e

SRC_DIR="${0:A:h}"
APP="$HOME/Applications/ProjectDock.app"
BIN="$APP/Contents/MacOS/ProjectDock"

echo "▸ Bundle hazırlanıyor…"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"

cat > "$APP/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleName</key>            <string>ProjectDock</string>
    <key>CFBundleDisplayName</key>     <string>ProjectDock</string>
    <key>CFBundleIdentifier</key>      <string>com.reputasyon.projectdock</string>
    <key>CFBundleVersion</key>         <string>1</string>
    <key>CFBundleShortVersionString</key><string>1.0</string>
    <key>CFBundlePackageType</key>     <string>APPL</string>
    <key>CFBundleExecutable</key>      <string>ProjectDock</string>
    <key>CFBundleIconFile</key>        <string>AppIcon</string>
    <key>LSMinimumSystemVersion</key>  <string>13.0</string>
    <key>LSUIElement</key>             <true/>
    <key>NSAppleEventsUsageDescription</key>
    <string>Ghostty'de yeni pencere açıp pane düzenini kurmak için klavye kısayolları gönderilir.</string>
</dict>
</plist>
PLIST

echo "▸ Derleniyor…"
swiftc -O \
    -framework Cocoa -framework SwiftUI -framework ServiceManagement \
    -o "$BIN" \
    "$SRC_DIR/main.swift"

echo "▸ İkonlar üretiliyor (cam logo)…"
swift "$SRC_DIR/makeicon.swift" "$APP/Contents/Resources" >/dev/null

echo "▸ Ad-hoc imzalanıyor…"
codesign --force --deep --sign - "$APP"

echo "✓ Hazır: $APP"
