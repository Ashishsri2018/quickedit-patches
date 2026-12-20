#!/usr/bin/env bash
# Installs the APK analysis toolchain used for Morphe patch work.
#   - apktool (latest GitHub release) and jadx (latest GitHub release) into $TOOLS_DIR
#   - Android build-tools (aapt2, dexdump, d8, apksigner) into $SDK_DIR/build-tools
# Idempotent: skips pieces that are already installed. Needs java 21, curl, jq, unzip.
# On instabox, sudo is passwordless so /opt is writable.
set -eu

TOOLS_DIR=${TOOLS_DIR:-/data/workspace/tools}
SDK_DIR=${SDK_DIR:-/opt/android-sdk}
BT_ZIP_URL=${BT_ZIP_URL:-https://dl.google.com/android/repository/build-tools_r34-linux.zip}
BT_VERSION=${BT_VERSION:-34.0.0}

mkdir -p "$TOOLS_DIR"
cd "$TOOLS_DIR"

if [ ! -f apktool.jar ]; then
    echo "Downloading apktool..."
    url=$(curl -sL https://api.github.com/repos/iBotPeaches/Apktool/releases/latest |
        jq -r '.assets[] | select(.name | test("^apktool_.*\\.jar$")) | .browser_download_url' | head -1)
    curl -L --fail -o apktool.jar "$url"
fi

if [ ! -x jadx/bin/jadx ]; then
    echo "Downloading jadx..."
    url=$(curl -sL https://api.github.com/repos/skylot/jadx/releases/latest |
        jq -r '.assets[] | select(.name | test("^jadx-[0-9.]+\\.zip$")) | .browser_download_url' | head -1)
    curl -L --fail -o jadx.zip "$url"
    unzip -q -o jadx.zip -d jadx
fi

if [ ! -x "$SDK_DIR/build-tools/$BT_VERSION/dexdump" ]; then
    echo "Installing Android build-tools $BT_VERSION into $SDK_DIR..."
    curl -L --fail -o build-tools.zip "$BT_ZIP_URL"
    rm -rf bt && unzip -q -o build-tools.zip -d bt
    src=$(find bt -maxdepth 1 -type d -name 'android-*' | head -1)
    sudo mkdir -p "$SDK_DIR/build-tools"
    sudo rm -rf "$SDK_DIR/build-tools/$BT_VERSION"
    sudo cp -r "$src" "$SDK_DIR/build-tools/$BT_VERSION"
    sudo chmod -R 755 "$SDK_DIR"
    rm -rf bt build-tools.zip
fi

echo "Tools ready:"
echo "  apktool: java -jar $TOOLS_DIR/apktool.jar"
echo "  jadx:    $TOOLS_DIR/jadx/bin/jadx"
echo "  aapt2:   $SDK_DIR/build-tools/$BT_VERSION/aapt2"
echo "  dexdump: $SDK_DIR/build-tools/$BT_VERSION/dexdump"
