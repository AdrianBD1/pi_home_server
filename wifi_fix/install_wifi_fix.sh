#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "=== 1. Updating system packages ==="
sudo apt update && sudo apt full-upgrade -y

echo "=== 2. Disabling cloud-init and backing up Netplan configs ==="
sudo touch /etc/cloud/cloud-init.disabled
sudo mkdir -p /usr/lib/netplan
if ls /etc/netplan/90-NM-*.yaml >/dev/null 2>&1; then
    sudo cp /etc/netplan/90-NM-*.yaml /usr/lib/netplan/
elif ls /etc/netplan/*.yaml >/dev/null 2>&1; then
    sudo cp /etc/netplan/*.yaml /usr/lib/netplan/
fi
sudo chmod 600 /usr/lib/netplan/*.yaml 2>/dev/null || true

echo "=== 3. Configuring Broadcom Wi-Fi driver and NetworkManager ==="
echo "options brcmfmac roamoff=1 feature_disable=0x2282000" | sudo tee /etc/modprobe.d/brcmfmac.conf > /dev/null
printf "[connection]\nwifi.powersave = 2\n\n[device]\nwifi.scan-rand-mac-address=no\n" | sudo tee /etc/NetworkManager/conf.d/99-wifi-fix.conf > /dev/null

echo "=== 4. Enabling persistent journald logs (50 MB max) ==="
sudo mkdir -p /var/log/journal /etc/systemd/journald.conf.d
printf "[Journal]\nStorage=persistent\nSystemMaxUse=50M\n" | sudo tee /etc/systemd/journald.conf.d/99-persistent.conf > /dev/null
sudo systemctl restart systemd-journald
sudo journalctl --flush

echo "=== 5. Setting up Wi-Fi reconnection watchdog ==="
echo "Available NetworkManager connections:"
nmcli -t -f NAME,TYPE,DEVICE connection show
echo ""

DEFAULT_CON=$(nmcli -t -f NAME,DEVICE connection show --active | awk -F: '$2=="wlan0"{print $1; exit}')
read -p "Enter your Wi-Fi connection name [$DEFAULT_CON]: " WIFI_CON
WIFI_CON=${WIFI_CON:-$DEFAULT_CON}

if [ -z "$WIFI_CON" ]; then
    echo "Error: Wi-Fi connection name cannot be empty."
    exit 1
fi

sudo tee /usr/local/sbin/wifi-watchdog.sh > /dev/null << EOF
#!/bin/bash
CON='$WIFI_CON'
EOF

sudo tee -a /usr/local/sbin/wifi-watchdog.sh > /dev/null << 'EOF'
DEV='wlan0'
st=$(nmcli -t -f DEVICE,STATE device status | awk -F: -v d="$DEV" '$1==d{print $2}')
[ "$st" = "disconnected" ] || exit 0
nmcli -t -f NAME connection show --active | grep -qx "$CON" && exit 0
nmcli connection up "$CON"
EOF

sudo chmod +x /usr/local/sbin/wifi-watchdog.sh

sudo cp "$SCRIPT_DIR/wifi-watchdog.service" /etc/systemd/system/
sudo cp "$SCRIPT_DIR/wifi-watchdog.timer" /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable --now wifi-watchdog.timer

echo "=== Done ==="
echo "Wi-Fi fix applied for connection '$WIFI_CON'. Reboot recommended: sudo reboot"
