#!/bin/bash
set -e
cd "$(dirname "$0")"

swift build -c release

APP_DIR="TodoRadar.app"
rm -rf "$APP_DIR"
mkdir -p "$APP_DIR/Contents/MacOS"
cp .build/release/TodoRadar "$APP_DIR/Contents/MacOS/TodoRadar"

cat > "$APP_DIR/Contents/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key><string>TodoRadar</string>
    <key>CFBundleIdentifier</key><string>com.air.todoradar</string>
    <key>CFBundleName</key><string>TodoRadar</string>
    <key>CFBundleDisplayName</key><string>오늘 할일 · TodoRadar</string>
    <key>CFBundlePackageType</key><string>APPL</string>
    <key>CFBundleShortVersionString</key><string>1.0</string>
    <key>CFBundleVersion</key><string>1</string>
    <key>LSMinimumSystemVersion</key><string>14.0</string>
    <key>NSHighResolutionCapable</key><true/>
    <key>LSApplicationCategoryType</key><string>public.app-category.productivity</string>
</dict>
</plist>
EOF

echo "Built $APP_DIR"
open "$APP_DIR"
