#!/bin/sh
# Packs the host program as an app, so that macOS gives its permissions to this
# program alone and not to the terminal it runs from. A changed program counts as
# another one, and has to be allowed again.
set -eu
cd "$(dirname "$0")/.."
moon build --release --target native host/main
app="host/dist/Desk Host.app"
mkdir -p "$app/Contents/MacOS"
cp _build/native/release/build/desk/host/main/main.exe "$app/Contents/MacOS/desk-host"
cat > "$app/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleExecutable</key><string>desk-host</string>
  <key>CFBundleIdentifier</key><string>io.github.bobzhang.desk.host</string>
  <key>CFBundleName</key><string>Desk Host</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>0.1</string>
  <key>LSMinimumSystemVersion</key><string>14.0</string>
  <key>LSUIElement</key><true/>
</dict>
</plist>
PLIST
codesign --force --sign - "$app"
echo "$app"
