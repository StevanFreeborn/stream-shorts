#!/usr/bin/env bash
set -euo pipefail

REPO="${REPO:-StevanFreeborn/stream-shorts}"
INSTALL_DIR="${INSTALL_DIR:-$HOME/stream-shorts}"
BIN_DIR="$INSTALL_DIR/bin"

OS="$(uname -s)"
case "$OS" in
  Linux)  PLATFORM="linux" ;;
  Darwin) PLATFORM="osx" ;;
  *)
    echo "Unsupported OS: $OS" >&2
    exit 1
    ;;
esac

ARCH="$(uname -m)"
case "$ARCH" in
  x86_64|amd64) ARCH="x64" ;;
  *)
    echo "Unsupported architecture: $ARCH (only x64 is currently published)" >&2
    exit 1
    ;;
esac

ASSET="stream_shorts_${PLATFORM}_${ARCH}.zip"
API_URL="https://api.github.com/repos/${REPO}/releases/latest"
ZIP_PATH="$INSTALL_DIR/$ASSET"

mkdir -p "$INSTALL_DIR"

if [ -d "$BIN_DIR" ]; then
  echo "Cleaning bin directory (preserving appsettings.json)..."
  find "$BIN_DIR" -mindepth 1 ! -name 'appsettings.json' -exec rm -rf {} +
else
  echo "Creating bin directory..."
  mkdir -p "$BIN_DIR"
fi

echo "Fetching latest release from $REPO..."
if command -v curl >/dev/null 2>&1; then
  DOWNLOAD_URL="$(curl -fsSL "$API_URL" | grep -o "\"browser_download_url\": *\"[^\"]*${ASSET}\"" | head -n1 | cut -d'"' -f4)"
else
  DOWNLOAD_URL="$(wget -qO- "$API_URL" | grep -o "\"browser_download_url\": *\"[^\"]*${ASSET}\"" | head -n1 | cut -d'"' -f4)"
fi

if [ -z "$DOWNLOAD_URL" ]; then
  echo "Could not find release asset: $ASSET" >&2
  exit 1
fi

echo "Downloading $ASSET..."
if command -v curl >/dev/null 2>&1; then
  curl -fL "$DOWNLOAD_URL" -o "$ZIP_PATH"
else
  wget -qO "$ZIP_PATH" "$DOWNLOAD_URL"
fi

echo "Extracting to $BIN_DIR..."
unzip -oq "$ZIP_PATH" -d "$BIN_DIR"
rm -f "$ZIP_PATH"

if [ -f "$BIN_DIR/StreamShorts.Console" ]; then
  mv -f "$BIN_DIR/StreamShorts.Console" "$BIN_DIR/stream-shorts"
  chmod +x "$BIN_DIR/stream-shorts"
fi

echo "StreamShorts installed to $BIN_DIR"
echo "Add $BIN_DIR to your PATH to run 'stream-shorts' from anywhere."
