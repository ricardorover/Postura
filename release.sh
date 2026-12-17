#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
command -v create-dmg >/dev/null || {
  echo "create-dmg is required. Install with: brew install create-dmg" >&2
  exit 1
}
mkdir -p .build
stage=$(mktemp -d .build/release.XXXXXXXX)
version=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' Resources/Info.plist)
name="Postura-$version-universal"
root="$stage/$name"
src="$root/Source"
mkdir -p "$src/.github/workflows" "$src/Resources" "$src/Tests"
cp LICENSE README.md README.pt-BR.md CONTRIBUTING.md CLA.md PRIVACY.md SECURITY.md "Como abrir.txt" build.sh test.sh release.sh .gitignore "$src/"
cp .github/pull_request_template.md "$src/.github/"
cp .github/workflows/ci.yml .github/workflows/release.yml "$src/.github/workflows/"
cp -R docs "$src/"
cp Resources/Info.plist Resources/AppIcon.icns Resources/AppIcon-1024.png Resources/Logo.png \
  Resources/dmg-background.png "Resources/Abrir Ajustes de Segurança.applescript" "$src/Resources/"
cp Tests/*.swift "$src/Tests/"
for file in Sources/*/*.swift; do
    mkdir -p "$src/$(dirname "$file")"
    cp "$file" "$src/$file"
done
cp LICENSE README.md README.pt-BR.md PRIVACY.md "Como abrir.txt" "$root/"
export SWIFT_MODULE_CACHE="$PWD/.build/modules"
(cd "$src"; ./test.sh; ./build.sh)
mv "$src/.build/Postura.app" "$root/"
mv "$src/.build" "$stage/cache"
ditto --norsrc --noextattr -c -k --keepParent "$root" "$stage/$name.zip"
mv "$stage/$name.zip" .build/
dmg_stage=$(mktemp -d .build/dmg.XXXXXXXX)
cp -R "$root/Postura.app" "$dmg_stage/"
cp "Como abrir.txt" "$dmg_stage/"
osacompile -o "$dmg_stage/Abrir Ajustes de Segurança.app" \
  "Resources/Abrir Ajustes de Segurança.applescript"
rm -f ".build/$name.dmg"
dmg_args=(
  --volname "Postura"
  --background "Resources/dmg-background.png"
  --window-pos 200 120
  --window-size 560 520
  --icon-size 110
  --icon "Postura.app" 140 160
  --icon "Como abrir.txt" 140 380
  --icon "Abrir Ajustes de Segurança.app" 400 380
  --hide-extension "Postura.app"
  --hide-extension "Como abrir.txt"
  --hide-extension "Abrir Ajustes de Segurança.app"
  --app-drop-link 400 160
  --overwrite
  ".build/$name.dmg"
  "$dmg_stage"
)
if [[ -n "${CI:-}" ]]; then
  dmg_args=(--skip-jenkins "${dmg_args[@]}")
fi
create-dmg "${dmg_args[@]}"
rm -rf "$dmg_stage"
shasum -a 256 ".build/$name.zip" ".build/$name.dmg"
