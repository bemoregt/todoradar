#!/bin/bash
# Builds a universal (Apple Silicon + Intel) release build, packages it as
# TodoRadar.app, ad-hoc signs it, and zips it into TodoRadar.zip ready to
# attach to a GitHub Release for the Homebrew cask to download.
set -e
cd "$(dirname "$0")"

swift build -c release --arch arm64 --arch x86_64

APP_DIR="TodoRadar.app"
rm -rf "$APP_DIR" TodoRadar.zip
mkdir -p "$APP_DIR/Contents/MacOS" "$APP_DIR/Contents/Resources"
cp .build/apple/Products/Release/TodoRadar "$APP_DIR/Contents/MacOS/TodoRadar"
if [ -f AppIcon.icns ]; then
  cp AppIcon.icns "$APP_DIR/Contents/Resources/AppIcon.icns"
fi

cat > "$APP_DIR/Contents/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key><string>TodoRadar</string>
    <key>CFBundleIconFile</key><string>AppIcon</string>
    <key>CFBundleIdentifier</key><string>com.bemoregt.todoradar</string>
    <key>CFBundleName</key><string>TodoRadar</string>
    <key>CFBundleDisplayName</key><string>오늘 할일 · TodoRadar</string>
    <key>CFBundlePackageType</key><string>APPL</string>
    <key>CFBundleShortVersionString</key><string>1.0.0</string>
    <key>CFBundleVersion</key><string>1</string>
    <key>LSMinimumSystemVersion</key><string>14.0</string>
    <key>NSHighResolutionCapable</key><true/>
    <key>LSApplicationCategoryType</key><string>public.app-category.productivity</string>
</dict>
</plist>
EOF

codesign --force --deep --sign - "$APP_DIR"
ditto -c -k --sequesterRsrc --keepParent "$APP_DIR" TodoRadar.zip

echo "Built $APP_DIR and TodoRadar.zip"
echo "sha256: $(shasum -a 256 TodoRadar.zip | awk '{print $1}')"
