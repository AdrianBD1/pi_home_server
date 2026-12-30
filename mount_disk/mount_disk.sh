#!/bin/bash
set -e

MOUNT_POINT="/mnt/Disk2"

echo "=== Detected Drives ==="
lsblk -f
echo ""

read -p "Paste the UUID of the drive to mount at $MOUNT_POINT: " DISK_UUID
read -p "Filesystem type (e.g. ext4, ntfs, exfat) [ext4]: " FS_TYPE
FS_TYPE=${FS_TYPE:-ext4}

sudo mkdir -p "$MOUNT_POINT"

# Backup fstab before modifying
sudo cp /etc/fstab /etc/fstab.bak

if grep -q "$DISK_UUID" /etc/fstab; then
    echo "This UUID already exists in /etc/fstab. No changes made."
else
    echo "UUID=$DISK_UUID $MOUNT_POINT $FS_TYPE defaults,nofail 0 2" | sudo tee -a /etc/fstab
    echo "Entry added to /etc/fstab."
fi

sudo systemctl daemon-reload
sudo mount -a

echo "=== Verification ==="
lsblk | grep -E "NAME|Disk2"
