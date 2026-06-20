#!/bin/zsh
set -e

# Önce uygulamayı derle
"$(dirname "$0")/build.sh"

APP="$HOME/Applications/Projelerim.app"
STAGE="$(mktemp -d)/Projelerim"
DMG="$HOME/Desktop/Projelerim.dmg"

echo "▸ DMG hazırlanıyor…"
mkdir -p "$STAGE"
cp -R "$APP" "$STAGE/"
ln -s /Applications "$STAGE/Applications"   # sürükle-bırak hedefi

rm -f "$DMG"
hdiutil create -volname "Projelerim" \
    -srcfolder "$STAGE" \
    -ov -format UDZO \
    "$DMG" >/dev/null

rm -rf "$(dirname "$STAGE")"
echo "✓ Hazır: $DMG"
