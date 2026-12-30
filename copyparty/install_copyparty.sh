#!/bin/bash
set -e

INSTALL_DIR="$HOME/copyparty"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "=== Installing Copyparty dependencies ==="
sudo apt update
sudo apt install -y --no-install-recommends python3-pil ffmpeg

echo "=== Downloading latest copyparty-sfx.py ==="
mkdir -p "$INSTALL_DIR"
wget -O "$INSTALL_DIR/copyparty-sfx.py" \
    https://github.com/9001/copyparty/releases/latest/download/copyparty-sfx.py

if [ ! -f "$INSTALL_DIR/cfg.txt" ]; then
    cp "$SCRIPT_DIR/cfg.txt.example" "$INSTALL_DIR/cfg.txt"
    echo "Template copied to $INSTALL_DIR/cfg.txt"
    echo "IMPORTANT: Set your passwords with: nano $INSTALL_DIR/cfg.txt"
else
    echo "$INSTALL_DIR/cfg.txt already exists, skipping."
fi
