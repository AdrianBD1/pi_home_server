#!/bin/bash
set -e

INSTALL_DIR="$HOME/remote_downloader"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
CRON_JOB="@reboot sleep 30 && /usr/local/bin/yt-dlp -U > /var/log/yt-dlp-update.log 2>&1"

echo "=== Installing downloader dependencies ==="
sudo apt update
sudo apt install -y --no-install-recommends aria2 ffmpeg

echo "=== Installing latest standalone yt-dlp ==="
sudo wget -O /usr/local/bin/yt-dlp \
    https://github.com/yt-dlp/yt-dlp/releases/latest/download/yt-dlp
sudo chmod a+rx /usr/local/bin/yt-dlp

echo "=== Creating destination folders ==="
mkdir -p /mnt/Disk2/Admin/Pending_downloads
mkdir -p /mnt/Disk2/Public/Pending_downloads

echo "=== Copying downloader.py to $INSTALL_DIR ==="
mkdir -p "$INSTALL_DIR"
cp "$SCRIPT_DIR/downloader.py" "$INSTALL_DIR/downloader.py"

echo "=== Configuring yt-dlp auto-update on reboot ==="
if sudo crontab -l 2>/dev/null | grep -Fq "yt-dlp -U"; then
    echo "yt-dlp auto-update cron job already exists, skipping."
else
    (sudo crontab -l 2>/dev/null; echo "$CRON_JOB") | sudo crontab -
    echo "Added @reboot cron job for yt-dlp auto-update."
fi

echo "=== Done ==="
echo "yt-dlp version: $(/usr/local/bin/yt-dlp --version)"
