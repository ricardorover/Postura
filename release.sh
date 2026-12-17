#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p .build
stage=$(mktemp -d .build/release.XXXXXXXX)
version=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' Resources/Info.plist)
name="Postura-$version-$(uname -m)"
root="$stage/$name"
src="$root/Source"
mkdir -p "$src/.github/workflows" "$src/Resources" "$src/Tests"
cp LICENSE README.md README.pt-BR.md CONTRIBUTING.md CLA.md PRIVACY.md build.sh test.sh release.sh .gitignore "$src/"
cp .github/pull_request_template.md "$src/.github/"
cp .github/workflows/ci.yml "$src/.github/workflows/"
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
shasum -a 256 ".build/$name.zip"
