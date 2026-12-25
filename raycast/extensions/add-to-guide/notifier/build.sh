#!/usr/bin/env bash
# Build the Add to Guide Notifications app, then send a test notification.
# It goes in Application Support, not Applications, so Raycast doesn't list it next to the real command.
# Needs only the Command Line Tools (xcode-select --install), not Xcode.

set -eu

cd "$(dirname "$0")"
export DEVELOPER_DIR=/Library/Developer/CommandLineTools

APP="$HOME/Library/Application Support/Add to Guide/Add to Guide Notifications.app"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp AppIcon.icns "$APP/Contents/Resources/AppIcon.icns"

cat > "$APP/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>CFBundleIdentifier</key><string>local.add-to-guide.notifier</string>
	<key>CFBundleName</key><string>Add to Guide Notifications</string>
	<key>CFBundleExecutable</key><string>notifier</string>
	<key>CFBundleIconFile</key><string>AppIcon</string>
	<key>CFBundlePackageType</key><string>APPL</string>
	<key>CFBundleShortVersionString</key><string>1.0</string>
	<key>CFBundleVersion</key><string>1</string>
	<key>LSMinimumSystemVersion</key><string>13.0</string>
	<key>LSUIElement</key><true/>
</dict>
</plist>
PLIST

swiftc -O -swift-version 5 -o "$APP/Contents/MacOS/notifier" main.swift
codesign --force --sign - "$APP"

# Tell macOS about the app, so notifications get its icon.
/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "$APP"

echo "Built $APP"
echo "If macOS asks, allow notifications from Add to Guide Notifications."
"$APP/Contents/MacOS/notifier" notify "Add to Guide is set up" "Test notification" "Click this to see the full message."
