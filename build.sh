#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
export MACOSX_DEPLOYMENT_TARGET=15.0
mkdir -p .build
app=$(mktemp -d .build/app.XXXXXXXX)/Postura.app
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp Resources/Info.plist "$app/Contents/"
cp LICENSE PRIVACY.md "$app/Contents/Resources/"
swiftc -swift-version 6 -parse-as-library -module-cache-path "${SWIFT_MODULE_CACHE:-.build/modules}" -O Sources/*/*.swift -o "$app/Contents/MacOS/Postura"
codesign --force --sign - "$app"
codesign --verify --strict "$app"
if [[ -e .build/Postura.app ]]; then mv .build/Postura.app "$(dirname "$app")/previous.app"; fi
mv "$app" .build/Postura.app
echo ".build/Postura.app"
