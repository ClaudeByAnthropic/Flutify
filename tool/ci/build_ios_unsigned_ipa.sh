#!/usr/bin/env bash
# Builds an unsigned iOS .ipa for sideloading.
# Expects Flutter 3.44.9 on PATH (installed by subosito/flutter-action@v2) on a macOS runner.
set -euo pipefail
cd "$(dirname "$0")/../.."

BUILD_NAME="${BUILD_NAME:-0.19.521}"
BUILD_NUMBER="${BUILD_NUMBER:-${GITHUB_RUN_NUMBER:-1}}"
RELEASE_TAG="${RELEASE_TAG:-v0.19.521-selftest}"

echo "=== Toolchain ==="
xcodebuild -version
flutter --version

echo "=== Rust iOS target ==="
rustup target add aarch64-apple-ios

echo "=== flutter pub get ==="
flutter pub get

echo "=== flutter build ios (release, no codesign) ==="
flutter build ios --release --no-codesign \
  --build-name="$BUILD_NAME" \
  --build-number="$BUILD_NUMBER" \
  --dart-define=FLUTIFY_RELEASE_TAG="$RELEASE_TAG"

APP="build/ios/iphoneos/Runner.app"
test -d "$APP" || { echo "Missing $APP"; exit 1; }

echo "=== Package unsigned IPA ==="
rm -rf Payload Flutify-ios-unsigned.ipa
mkdir -p Payload
cp -R "$APP" Payload/Runner.app
zip -qry Flutify-ios-unsigned.ipa Payload

unzip -l Flutify-ios-unsigned.ipa | head -20
ls -lh Flutify-ios-unsigned.ipa
