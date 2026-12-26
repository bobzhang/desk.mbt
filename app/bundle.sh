#!/bin/sh
# Packs the viewer as app/packed/Desk.app, which needs neither a terminal nor
# Proton in ~/.proton. macOS then asks for its permissions in its own name. It has
# no signature of a known developer, so a changed program counts as another one
# and has to be allowed again.
set -eu
cd "$(dirname "$0")/.."

runtime=$(ls -d "$HOME"/.proton/store/*/cef-*/runtime 2>/dev/null | tail -1)
helper=$(ls "$HOME"/.proton/subprocesses/*/0.12.0/cef_process 2>/dev/null | tail -1)
if [ -z "$runtime" ] || [ -z "$helper" ]; then
  echo "Proton 0.12.0's runtime is not installed; see app/README.md" >&2
  exit 1
fi

app=app/packed/Desk.app
if pgrep -f "$app/Contents/MacOS/Desk" >/dev/null; then
  echo "Desk is running. Quit it first, since this replaces it." >&2
  exit 1
fi
app/build.sh
moon -C app build --release main --target native

# plist <file> <identifier> <name> <more>
plist() {
  cat > "$1" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleExecutable</key><string>$3</string>
  <key>CFBundleIdentifier</key><string>$2</string>
  <key>CFBundleName</key><string>$3</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>0.1</string>
  <key>LSMinimumSystemVersion</key><string>14.0</string>
  <key>NSHighResolutionCapable</key><true/>
  $4
</dict>
</plist>
PLIST
}

rm -rf "$app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp app/_build/native/release/build/desk_app/main/main.exe "$app/Contents/MacOS/Desk"
# Proton finds the first by the app's name. Chromium adds the rest of the name
# for some of its processes: without "Renderer", the window stays empty.
for kind in "" " (Alerts)" " (GPU)" " (Plugin)" " (Renderer)"; do
  name="Desk Helper$kind"
  inside="$app/Contents/Frameworks/$name.app"
  mkdir -p "$inside/Contents/MacOS"
  cp "$helper" "$inside/Contents/MacOS/$name"
  id=$(echo "$kind" | tr -d ' ()' | tr '[:upper:]' '[:lower:]')
  plist "$inside/Contents/Info.plist" "dev.desk.viewer.helper${id:+.$id}" \
    "$name" '<key>LSUIElement</key><true/>'
  codesign --force --sign - "$inside"
done
# Clones, which take no space of their own on the same disk.
cp -cR "$runtime" "$app/Contents/Resources/proton"
cp -R app/dist "$app/Contents/Resources/dist"
cp app/icon/Desk.icns "$app/Contents/Resources/Desk.icns"
# Tells Proton that this is a packed app. The identifier must be that of the
# program, in app/main/main.mbt.
echo '{"identifier":"dev.desk.viewer"}' > "$app/Contents/Resources/proton-package.json"
plist "$app/Contents/Info.plist" dev.desk.viewer Desk \
  '<key>CFBundleIconFile</key><string>Desk</string>
  <key>NSLocalNetworkUsageDescription</key><string>To connect straight to machines in your network, and to find them.</string>'
codesign --force --sign - "$app"
echo "$app"
