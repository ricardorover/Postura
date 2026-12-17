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
cp LICENSE README.md README.pt-BR.md CONTRIBUTING.md CLA.md PRIVACY.md SECURITY.md build.sh test.sh release.sh .gitignore "$src/"
cp .github/pull_request_template.md "$src/.github/"
cp .github/workflows/ci.yml .github/workflows/release.yml "$src/.github/workflows/"
cp -R docs "$src/"
cp Resources/Info.plist "$src/Resources/"
cp Tests/*.swift "$src/Tests/"
for file in Sources/*/*.swift; do
    mkdir -p "$src/$(dirname "$file")"
    cp "$file" "$src/$file"
done
cp LICENSE README.md README.pt-BR.md PRIVACY.md "$root/"
export SWIFT_MODULE_CACHE="$PWD/.build/modules"
(cd "$src"; ./test.sh; ./build.sh)
mv "$src/.build/Postura.app" "$root/"
mv "$src/.build" "$stage/cache"
ditto --norsrc --noextattr -c -k --keepParent "$root" "$stage/$name.zip"
mv "$stage/$name.zip" .build/
dmg_stage=$(mktemp -d .build/dmg.XXXXXXXX)
cp -R "$root/Postura.app" "$dmg_stage/"
rm -f ".build/$name.dmg"
layout=()
if [[ -n "${CI:-}" ]]; then
  layout=(--skip-jenkins)
fi
create-dmg \
  "${layout[@]}" \
  --volname "Postura" \
  --window-pos 200 120 \
  --window-size 540 380 \
  --icon-size 128 \
  --icon "Postura.app" 140 180 \
  --hide-extension "Postura.app" \
  --app-drop-link 400 180 \
  --overwrite \
  ".build/$name.dmg" \
  "$dmg_stage"
rm -rf "$dmg_stage"
shasum -a 256 ".build/$name.zip" ".build/$name.dmg"
