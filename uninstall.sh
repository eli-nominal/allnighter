#!/usr/bin/env bash
# Removes everything setup.sh installed and turns normal sleep back on.
set -euo pipefail

LABEL="io.github.randamit123.allnighter"
SUDOERS="/etc/sudoers.d/allnighter_$(id -un | tr -c 'A-Za-z0-9_\n' _)"

launchctl bootout "gui/$(id -u)/$LABEL" 2>/dev/null || true
pkill -x Allnighter 2>/dev/null || true
rm -f "$HOME/Library/LaunchAgents/$LABEL.plist"
rm -rf "$HOME/Applications/Allnighter.app"

osascript -e "do shell script \"/usr/bin/pmset -a disablesleep 0; /bin/rm -f $SUDOERS\" with administrator privileges"

echo "Allnighter removed. Sleep is back to normal."
