#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
export MACOSX_DEPLOYMENT_TARGET=15.0
mkdir -p .build
cache="${SWIFT_MODULE_CACHE:-.build/modules}"
mkdir -p "$cache"
app=$(mktemp -d .build/app.XXXXXXXX)/Postura.app
bin=$(dirname "$app")
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp Resources/Info.plist "$app/Contents/"
cp Resources/AppIcon.icns "$app/Contents/Resources/"
cp LICENSE PRIVACY.md "$app/Contents/Resources/"
for arch in arm64 x86_64; do
  swiftc -swift-version 6 -parse-as-library \
    -target "${arch}-apple-macosx${MACOSX_DEPLOYMENT_TARGET}" \
    -module-cache-path "$cache" -O Sources/*/*.swift \
    -o "$bin/Postura.$arch"
done
lipo -create "$bin/Postura.arm64" "$bin/Postura.x86_64" -output "$app/Contents/MacOS/Postura"
rm -f "$bin/Postura.arm64" "$bin/Postura.x86_64"
codesign --force --sign - "$app"
codesign --verify --strict "$app"
lipo -info "$app/Contents/MacOS/Postura"
if [[ -e .build/Postura.app ]]; then mv .build/Postura.app "$(dirname "$app")/previous.app"; fi
mv "$app" .build/Postura.app
echo ".build/Postura.app"
