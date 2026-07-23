#!/bin/zsh
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
SRC="$ROOT/Topit"
KS="$ROOT/vendor/KeyboardShortcuts/Sources/KeyboardShortcuts"
BUILD="$ROOT/build"
APP="$BUILD/Topit.app"
CONTENTS="$APP/Contents"
MACOS_DIR="$CONTENTS/MacOS"
RES="$CONTENTS/Resources"
MIN_OS="15.0"
ARCH="$(uname -m)"
TARGET="${ARCH}-apple-macos${MIN_OS}"
SDK="$(xcrun --sdk macosx --show-sdk-path)"
SWIFTC="$(xcrun --find swiftc)"
TOOLCHAIN_USR="$(cd "$(dirname "$SWIFTC")/.." && pwd)"
VERSION="0.1.6"
BUNDLE_ID="com.lihaoyun6.Topit"

echo "==> Cleaning $BUILD/Topit.app (keep manual_assets if present)"
rm -rf "$APP"
mkdir -p "$MACOS_DIR" "$RES"

MANUAL="$ROOT/build/manual_assets"
if [[ ! -d "$MANUAL" ]]; then
  echo "ERROR: $MANUAL missing. Re-run asset export first."
  exit 1
fi

echo "==> Copying manual image/icon resources"
# Prefer real pngs (skip AppleDouble)
find "$MANUAL" -maxdepth 1 \( -name '*.png' -o -name '*.icns' \) ! -name '._*' -exec cp {} "$RES/" \;
# window.select is not a real png; remove if present
rm -f "$RES/window.select.png"

echo "==> Copying localizations"
for lproj in "$SRC"/*.lproj; do
  [[ -d "$lproj" ]] || continue
  name="$(basename "$lproj")"
  mkdir -p "$RES/$name"
  # skip AppleDouble
  find "$lproj" -type f ! -name '._*' -exec cp {} "$RES/$name/" \;
done
if [[ -d "$KS/Localization" ]]; then
  for lproj in "$KS/Localization"/*.lproj; do
    [[ -d "$lproj" ]] || continue
    name="$(basename "$lproj")"
    mkdir -p "$RES/$name"
    find "$lproj" -type f ! -name '._*' -exec cp {} "$RES/$name/" \;
  done
fi
[[ -f "$SRC/Base.lproj/Credits.rtf" ]] && cp "$SRC/Base.lproj/Credits.rtf" "$RES/" || true

echo "==> Writing Info.plist"
cat > "$CONTENTS/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>CFBundleDevelopmentRegion</key>
	<string>en</string>
	<key>CFBundleExecutable</key>
	<string>Topit</string>
	<key>CFBundleIconFile</key>
	<string>AppIcon</string>
	<key>CFBundleIdentifier</key>
	<string>${BUNDLE_ID}</string>
	<key>CFBundleInfoDictionaryVersion</key>
	<string>6.0</string>
	<key>CFBundleName</key>
	<string>Topit</string>
	<key>CFBundleDisplayName</key>
	<string>Topit</string>
	<key>CFBundlePackageType</key>
	<string>APPL</string>
	<key>CFBundleShortVersionString</key>
	<string>${VERSION}</string>
	<key>CFBundleVersion</key>
	<string>${VERSION}</string>
	<key>LSMinimumSystemVersion</key>
	<string>${MIN_OS}</string>
	<key>LSApplicationCategoryType</key>
	<string>public.app-category.utilities</string>
	<key>LSUIElement</key>
	<false/>
	<key>NSHighResolutionCapable</key>
	<true/>
	<key>NSPrincipalClass</key>
	<string>NSApplication</string>
	<key>NSAppleEventsUsageDescription</key>
	<string>Topit uses Apple Events to control pinned windows.</string>
	<key>NSAppleScriptEnabled</key>
	<true/>
	<key>NSScreenCaptureUsageDescription</key>
	<string>Topit needs Screen Recording permission to capture and pin windows on top of your workspace.</string>
</dict>
</plist>
PLIST

echo "==> Collecting Swift sources"
typeset -a APP_SWIFT_FILES
while IFS= read -r f; do
  case "$f" in
    */._*) continue ;;
  esac
  APP_SWIFT_FILES+=("$f")
done < <(find "$SRC" -name "*.swift" ! -path "*/Preview Content/*" ! -name "._*" | sort)

typeset -a KS_SWIFT_FILES
while IFS= read -r f; do
  case "$f" in
    */._*) continue ;;
  esac
  KS_SWIFT_FILES+=("$f")
done < <(find "$KS" -name "*.swift" ! -name "._*" | sort)

echo "    ${#APP_SWIFT_FILES[@]} app + ${#KS_SWIFT_FILES[@]} KeyboardShortcuts files for $TARGET"
echo "==> Compiling"
typeset -a TOOLCHAIN_ARGS
if [[ -f "$TOOLCHAIN_USR/include/swift/module.modulemap" &&
      -f "$TOOLCHAIN_USR/include/swift/bridging.modulemap" ]]; then
  # Some upgraded Command Line Tools installations leave two module maps that
  # both define SwiftBridging. Redirect only Swift's resource lookup through a
  # local shim so the stale duplicate is ignored without changing system files.
  SHIM="$BUILD/toolchain-shim"
  rm -rf "$SHIM"
  mkdir -p "$SHIM/usr/lib" "$SHIM/usr/include/swift"
  ln -s "$TOOLCHAIN_USR/lib/swift" "$SHIM/usr/lib/swift"
  ln -s "$ROOT/toolchain/empty.modulemap" "$SHIM/usr/include/swift/bridging.modulemap"
  ln -s "$TOOLCHAIN_USR/include/swift/bridging" "$SHIM/usr/include/swift/bridging"
  TOOLCHAIN_ARGS=(-resource-dir "$SHIM/usr/lib/swift")
  echo "    Using local SwiftBridging module-map shim"
fi

KS_BUILD="$BUILD/derived/KeyboardShortcuts"
rm -rf "$KS_BUILD"
mkdir -p "$KS_BUILD"

echo "    Building KeyboardShortcuts module"
"$SWIFTC" \
  -swift-version 5 \
  -Onone \
  "${TOOLCHAIN_ARGS[@]}" \
  -target "$TARGET" \
  -sdk "$SDK" \
  -parse-as-library \
  -emit-library \
  -static \
  -emit-module \
  -emit-module-path "$KS_BUILD/KeyboardShortcuts.swiftmodule" \
  -module-name KeyboardShortcuts \
  -framework SwiftUI \
  -framework AppKit \
  -framework Carbon \
  -o "$KS_BUILD/libKeyboardShortcuts.a" \
  "${KS_SWIFT_FILES[@]}"

echo "    Building Topit executable"
"$SWIFTC" \
  -swift-version 5 \
  -Onone \
  "${TOOLCHAIN_ARGS[@]}" \
  -target "$TARGET" \
  -sdk "$SDK" \
  -parse-as-library \
  -framework SwiftUI \
  -framework AppKit \
  -framework Cocoa \
  -framework Foundation \
  -framework ScreenCaptureKit \
  -framework AVFoundation \
  -framework CoreMedia \
  -framework CoreGraphics \
  -framework CoreImage \
  -framework QuartzCore \
  -framework Carbon \
  -framework ServiceManagement \
  -framework ApplicationServices \
  -I "$KS_BUILD" \
  -L "$KS_BUILD" \
  -lKeyboardShortcuts \
  -Xlinker -rpath -Xlinker @executable_path/../Frameworks \
  -o "$MACOS_DIR/Topit" \
  "${APP_SWIFT_FILES[@]}"

echo "==> PkgInfo + ad-hoc sign"
echo -n "APPL????" > "$CONTENTS/PkgInfo"
# External drives can create AppleDouble files while the bundle is assembled.
# They are metadata, not executable components, and make codesign reject the app.
find "$APP" -name '._*' -delete
# Ensure no quarantine / extended attrs on USB copies
xattr -cr "$APP" 2>/dev/null || true
codesign --force --deep --sign - \
  --requirements '=designated => identifier "com.lihaoyun6.Topit"' \
  --entitlements "$SRC/Topit.entitlements" \
  "$APP" 2>/dev/null || codesign --force --deep --sign - \
  --requirements '=designated => identifier "com.lihaoyun6.Topit"' \
  "$APP"

echo "==> Built: $APP"
file "$MACOS_DIR/Topit"
du -sh "$APP"
codesign -dv --verbose=2 "$APP" 2>&1 | head -15
echo "OK"
