#!/usr/bin/env bash
# Set up the weekly Superwhisper backup on this Mac. Safe to run again.
# It builds a small app because macOS blocks background scripts from Documents.
# The app can be allowed on its own, instead of giving every shell script full disk access.

set -eu

LABEL="com.jasonstinson.superwhisper-backup"
SCRIPT="$(cd "$(dirname "$0")" && pwd)/backup.zsh"
COMMAND="$HOME/.local/bin/superwhisper-dropbox-backup"
APP="$HOME/Applications/Superwhisper Backup.app"
AGENT="$HOME/Library/LaunchAgents/$LABEL.plist"

if [ ! -d "$HOME/Dropbox" ]; then
  echo "Set up Dropbox first. $HOME/Dropbox doesn't exist." >&2
  exit 1
fi

mkdir -p "$HOME/Dropbox/Superwhisper Recordings" "$HOME/.local/bin" "$HOME/Applications" "$HOME/Library/LaunchAgents" "$HOME/Library/Logs"
ln -sf "$SCRIPT" "$COMMAND"

# Keep an app that already works. Rebuilding it makes macOS ask for permission again.
if codesign -v "$APP" 2>/dev/null; then
  echo "Keeping the existing app"
else
  osacompile -o "$APP" \
    -e 'try' \
    -e 'do shell script quoted form of ((POSIX path of (path to home folder)) & ".local/bin/superwhisper-dropbox-backup")' \
    -e 'end try'
  INFO="$APP/Contents/Info.plist"
  plutil -replace CFBundleIdentifier -string "$LABEL" "$INFO"
  plutil -replace CFBundleName -string "Superwhisper Backup" "$INFO"
  plutil -replace LSUIElement -bool true "$INFO"
  plutil -replace NSDocumentsFolderUsageDescription -string "Copies your Superwhisper recordings to Dropbox every Sunday." "$INFO"
  codesign --force --sign - "$APP"
  echo "Built $APP"
fi

# Sunday at 9 AM. RunAtLoad also runs it at login, where the script exits unless a backup is overdue.
cat > "$AGENT" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>Label</key><string>$LABEL</string>
	<key>ProgramArguments</key><array><string>$APP/Contents/MacOS/applet</string></array>
	<key>StartCalendarInterval</key><dict>
		<key>Weekday</key><integer>0</integer>
		<key>Hour</key><integer>9</integer>
		<key>Minute</key><integer>0</integer>
	</dict>
	<key>RunAtLoad</key><true/>
	<key>StandardErrorPath</key><string>$HOME/Library/Logs/superwhisper-backup.log</string>
</dict>
</plist>
PLIST

launchctl bootout "gui/$(id -u)/$LABEL" 2>/dev/null && sleep 1
launchctl bootstrap "gui/$(id -u)" "$AGENT"

echo "Scheduled for Sundays at 9 AM."
echo "If macOS asks, allow Superwhisper Backup to access the folder. Then check the result with:"
echo "  tail ~/Library/Logs/superwhisper-backup.log"
