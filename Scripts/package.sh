#!/bin/bash
# Local native macOS release build and ad-hoc signed .app packager for Lernraum.
set -euo pipefail
cd "$(dirname "$0")/.."

# 1. Generate Apple-style AppIcon.icns if missing or icon script updated
if [[ ! -f Packaging/AppIcon.icns ]] || [[ Scripts/GenerateIcon.swift -nt Packaging/AppIcon.icns ]]; then
    mkdir -p .work/clang Packaging
    CLANG_MODULE_CACHE_PATH="$PWD/.work/clang" swift Scripts/GenerateIcon.swift Packaging/AppIcon.icns
fi

# 2. Release build via sandbox-safe local SwiftPM helper
./Scripts/swift-local.sh build -c release -j 6
bin="$(./Scripts/swift-local.sh build -c release --show-bin-path)/Lernraum"

# 3. Assemble native macOS .app bundle
mkdir -p dist .work
stage="$(mktemp -d "$PWD/.work/package.XXXXXX")"
app="$stage/Lernraum.app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"

install -m 755 "$bin" "$app/Contents/MacOS/Lernraum"
if codesign --remove-signature "$app/Contents/MacOS/Lernraum" 2>/dev/null; then
    xcrun strip -S "$app/Contents/MacOS/Lernraum" 2>/dev/null || true
fi
install -m 644 Packaging/Info.plist "$app/Contents/Info.plist"
install -m 644 Packaging/AppIcon.icns "$app/Contents/Resources/AppIcon.icns"
install -m 644 Packaging/goethe_lexicon.json "$app/Contents/Resources/goethe_lexicon.json"

# 4. Validate Info.plist & ad-hoc sign strictly
plutil -lint "$app/Contents/Info.plist"
codesign --force --sign - --timestamp=none --identifier app.lernraum.mac "$app"
codesign --verify --strict --verbose=2 "$app"

# 5. Atomic swap into dist/Lernraum.app
if [[ -e dist/Lernraum.app ]]; then
    rm -rf "$stage/previous.app"
    mv dist/Lernraum.app "$stage/previous.app"
fi
mv "$app" dist/Lernraum.app
rm -rf "$stage"

echo "Built native macOS app: $PWD/dist/Lernraum.app"
