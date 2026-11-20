#!/usr/bin/env bash
# Builds build/Allnighter.app and runs its self-test. Installs nothing.
set -euo pipefail
cd "$(dirname "$0")"

APP="build/Allnighter.app"
EXEC="$APP/Contents/MacOS/Allnighter"

rm -rf "$APP"
mkdir -p "$(dirname "$EXEC")"

/usr/bin/swiftc -O -target "$(uname -m)-apple-macos13.0" main.swift -o "$EXEC"

cat > "$APP/Contents/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleName</key>
    <string>Allnighter</string>
    <key>CFBundleIdentifier</key>
    <string>io.github.randamit123.allnighter</string>
    <key>CFBundleExecutable</key>
    <string>Allnighter</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0.0</string>
    <key>LSUIElement</key>
    <true/>
    <key>LSMinimumSystemVersion</key>
    <string>13.0</string>
</dict>
</plist>
EOF

/usr/bin/codesign --force --sign - "$APP" 2>/dev/null
"$EXEC" --selftest
echo "Built $APP"
