#!/bin/sh
# Tests the keyboard's Swift on real text fields. It's built into a small app of its own, without Expo or React Native, and
# run in a simulator.
#
#   npm run test:ios               in the simulator that is booted
#   npm run test:ios -- <udid>     in another one
set -eu
cd "$(dirname "$0")/../.."
device=${1:-booted}
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
app="$work/KeyboardTests.app"
mkdir -p "$app/ExpoIslamicKeyboard.bundle"

cp ios/Fonts/* "$app/ExpoIslamicKeyboard.bundle/"
cp test/ios/Info.plist "$app/Info.plist"
node --import tsx test/ios/layouts.ts "$app"

# Everything but the two files that need Expo.
sources=$(ls ios/*.swift | grep -v '/IslamicKeyboard')
# shellcheck disable=SC2086
xcrun --sdk iphonesimulator swiftc -swift-version 5 -target "$(uname -m)-apple-ios17.0-simulator" \
  -module-name KeyboardTests $sources test/ios/*.swift -o "$app/KeyboardTests"

xcrun simctl install "$device" "$app"
xcrun simctl launch --console-pty --terminate-running-process "$device" expo.modules.islamickeyboard.tests \
  </dev/null | tr -d '\r' | tee "$work/log" | grep -E '^(ok|FAILED|measured|passed)' || true
xcrun simctl uninstall "$device" expo.modules.islamickeyboard.tests
grep -qx 'passed: all' "$work/log"
