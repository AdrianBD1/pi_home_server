#!/bin/bash
set -e

MOUNT_POINT="/mnt/Disk2"
MOUNT_UNIT=$(systemd-escape -p --suffix=mount "$MOUNT_POINT")
UDEV_RULE="/etc/udev/rules.d/99-disk2-automount.rules"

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
    echo "This UUID already exists in /etc/fstab. Check that it uses 'defaults,nofail,noauto'."
else
    echo "UUID=$DISK_UUID $MOUNT_POINT $FS_TYPE defaults,nofail,noauto 0 2" | sudo tee -a /etc/fstab > /dev/null
    echo "Entry added to /etc/fstab."
fi

echo "=== Creating udev automount rule for hotplugging ==="
echo "ACTION==\"add\", SUBSYSTEM==\"block\", ENV{ID_FS_UUID}==\"$DISK_UUID\", TAG+=\"systemd\", ENV{SYSTEMD_WANTS}+=\"$MOUNT_UNIT\"" | sudo tee "$UDEV_RULE" > /dev/null
sudo udevadm control --reload-rules

sudo systemctl daemon-reload
sudo systemctl start "$MOUNT_UNIT"

echo "=== Verification ==="
lsblk | grep -E "NAME|Disk2"
