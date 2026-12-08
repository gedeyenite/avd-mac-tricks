#!/bin/bash
set -e

echo "⚡ Installing Native Swift AVD Text Typers (type_avd_text & type_alt_code)..."

if ! command -v swiftc >/dev/null 2>&1; then
  echo "❌ Swift compiler (swiftc) not found."
  echo "   Install Apple's free Command Line Tools first with:"
  echo "   xcode-select --install"
  exit 1
fi

BIN_DIR="$HOME/.config/karabiner/bin"
mkdir -p "$BIN_DIR"

BASE_URL="https://raw.githubusercontent.com/gedeyenite/avd-mac-tricks/master/public/tools"

echo "📥 Downloading type_avd_text.swift..."
curl -fsSL "$BASE_URL/type_avd_text.swift" -o "$BIN_DIR/type_avd_text.swift"

echo "📥 Downloading type_alt_code.swift..."
curl -fsSL "$BASE_URL/type_alt_code.swift" -o "$BIN_DIR/type_alt_code.swift"

echo "🔨 Compiling native macOS binaries (zero Gatekeeper quarantine)..."
swiftc -O "$BIN_DIR/type_avd_text.swift" -o "$BIN_DIR/type_avd_text"
swiftc -O "$BIN_DIR/type_alt_code.swift" -o "$BIN_DIR/type_alt_code"

chmod +x "$BIN_DIR/type_avd_text" "$BIN_DIR/type_alt_code"

echo "✅ Compiled and installed to $BIN_DIR:"
echo "   • $BIN_DIR/type_avd_text"
echo "   • $BIN_DIR/type_alt_code"
echo ""
echo "🔎 Checking macOS Accessibility trust..."
if "$BIN_DIR/type_alt_code" --check; then
  echo "✅ Ready! You can now call type_avd_text or type_alt_code from Keyboard Maestro."
else
  echo "⚠️  Accessibility permission needed for your Terminal / Keyboard Maestro Engine."
  echo "   Go to System Settings → Privacy & Security → Accessibility and enable Keyboard Maestro Engine."
fi
