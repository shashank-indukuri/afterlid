#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

app=build/Afterlid.app
binary=$(swift build --disable-sandbox -c release --show-bin-path)/Afterlid
rm -rf "$app"
mkdir -p "$app/Contents/MacOS"
cp "$binary" "$app/Contents/MacOS/Afterlid"
cp Resources/Info.plist "$app/Contents/Info.plist"
mkdir -p "$app/Contents/Library/LaunchAgents"
cp Resources/app.afterlid.plist "$app/Contents/Library/LaunchAgents/"
codesign --force --sign - --options runtime "$app"
codesign --verify --strict "$app"
echo "Built $app"
