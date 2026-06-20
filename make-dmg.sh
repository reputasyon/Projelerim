#!/bin/zsh
set -e

# Önce uygulamayı derle
"${0:A:h}/build.sh"

APP="$HOME/Applications/ProjectDock.app"
STAGE="$(mktemp -d)/ProjectDock"
DMG="$HOME/Desktop/ProjectDock.dmg"

echo "▸ DMG hazırlanıyor…"
mkdir -p "$STAGE"
cp -R "$APP" "$STAGE/"
ln -s /Applications "$STAGE/Applications"   # sürükle-bırak hedefi

rm -f "$DMG"
hdiutil create -volname "ProjectDock" \
    -srcfolder "$STAGE" \
    -ov -format UDZO \
    "$DMG" >/dev/null

rm -rf "$(dirname "$STAGE")"
echo "✓ Hazır: $DMG"
