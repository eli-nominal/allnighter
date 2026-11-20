#!/usr/bin/env bash
# Builds and installs Allnighter for the current user:
#   1. the app, in ~/Applications
#   2. a sudoers rule so the toggle never asks for a password
#   3. a LaunchAgent that starts it at login and relaunches it if it quits
# Safe to re-run; asks for your password only when your sudoers rule is missing.
set -euo pipefail

if [ "$(id -u)" -eq 0 ]; then
    echo "Run without sudo; you will be asked for your password if needed." >&2
    exit 1
fi
cd "$(dirname "$0")"

LABEL="io.github.randamit123.allnighter"
APP="$HOME/Applications/Allnighter.app"
PLIST="$HOME/Library/LaunchAgents/$LABEL.plist"
# One rule file per user. sudo ignores files in sudoers.d whose names contain a dot.
SUDOERS="/etc/sudoers.d/allnighter_$(id -un | tr -c 'A-Za-z0-9_\n' _)"
RULE="$(id -un) ALL=(root) NOPASSWD: /usr/bin/pmset -a disablesleep 1, /usr/bin/pmset -a disablesleep 0"

./build.sh

# Install the rule first, so cancelling the password dialog leaves any running copy untouched.
if [ ! -f "$SUDOERS" ]; then
    tmp="$(mktemp /tmp/allnighter.XXXXXX)"
    trap 'rm -f "$tmp"' EXIT
    echo "$RULE" > "$tmp"
    # The macOS password dialog works even when there is no terminal for sudo.
    osascript -e "do shell script \"/usr/sbin/visudo -cf '$tmp' && /usr/bin/install -m 0440 -o root -g wheel '$tmp' $SUDOERS\" with administrator privileges"
fi

# Stop the running copy before replacing it, so launchd doesn't relaunch the old one.
launchctl bootout "gui/$(id -u)/$LABEL" 2>/dev/null || true
pkill -x Allnighter 2>/dev/null || true

mkdir -p "$(dirname "$APP")"
rm -rf "$APP"
cp -R build/Allnighter.app "$APP"

mkdir -p "$(dirname "$PLIST")"
cat > "$PLIST" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>$LABEL</string>
    <key>ProgramArguments</key>
    <array>
        <string>$APP/Contents/MacOS/Allnighter</string>
    </array>
    <key>RunAtLoad</key>
    <true/>
    <key>KeepAlive</key>
    <true/>
</dict>
</plist>
EOF
launchctl bootstrap "gui/$(id -u)" "$PLIST"

echo "Allnighter installed. Look for the moon icon in the menu bar."
