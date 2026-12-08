#!/bin/bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

echo "Building K-Tech Input Guard..."
xcodebuild \
  -project "K-Tech Input Guard.xcodeproj" \
  -scheme "K-Tech Input Guard" \
  -configuration Release \
  -derivedDataPath build \
  CODE_SIGN_IDENTITY="-" \
  CODE_SIGNING_ALLOWED=YES \
  build

APP="build/Build/Products/Release/K-Tech Input Guard.app"
if [[ ! -d "$APP" ]]; then
  echo "Build failed: app not found" >&2
  exit 1
fi

VERSION=$(/usr/libexec/PlistBuddy -c "Print :CFBundleShortVersionString" "$APP/Contents/Info.plist")
DMG_DIR="$ROOT/dist"
mkdir -p "$DMG_DIR"
STAGE="$DMG_DIR/stage"
DMG_NAME="K-Tech-Input-Guard-${VERSION}.dmg"
rm -rf "$STAGE" "$DMG_DIR/$DMG_NAME"
mkdir -p "$STAGE"
cp -R "$APP" "$STAGE/"
ln -s /Applications "$STAGE/Applications"

hdiutil create -volname "K-Tech Input Guard" -srcfolder "$STAGE" -ov -format UDZO "$DMG_DIR/$DMG_NAME"
rm -rf "$STAGE"
echo "Created $DMG_DIR/$DMG_NAME"