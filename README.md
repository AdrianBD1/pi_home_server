# Pi Home Server

Modular setup for a Raspberry Pi home server featuring network file storage, remote web downloading, and automated media backups.

## Prerequisites
1. Flash Raspberry Pi OS Lite (64-bit) with SSH enabled.
2. Assign a static IP to the Raspberry Pi on your router (e.g., `192.168.1.245`).
3. Install Git and clone this repository:
   ```bash
   sudo apt update && sudo apt install -y git
   git clone [https://github.com/AdrianBD1/pi_home_server](https://github.com/AdrianBD1/pi_home_server) ~/pi-home-server
   cd ~/pi-home-server
   ```

---

## 0. Wi-Fi Stability Fix (Raspberry Pi 5 / Debian Trixie Lite)
Prevents the Pi 5 from losing Wi-Fi connectivity after extended uptime by disabling `cloud-init`, disabling Wi-Fi power-saving and roaming on the Broadcom driver, enabling persistent `journald` logs (50 MB cap), and adding a 30-second NetworkManager reconnection watchdog.

```bash
chmod +x wifi_fix/install_wifi_fix.sh
./wifi_fix/install_wifi_fix.sh
sudo reboot
```

Verify the watchdog timer is active after reboot:
```bash
systemctl status wifi-watchdog.timer
```

---

## 1. Base: Mount External HDD (Hotplug Automount)
Connect your external drive and run the interactive script to register it in `/etc/fstab` (`noauto,nofail`) and create a `udev` rule so `/mnt/Disk2` mounts automatically whenever the USB drive is plugged in (at boot or later):

```bash
chmod +x mount_disk/mount_disk.sh
./mount_disk/mount_disk.sh
```

---

## 2. Copyparty (Core File Server)
1. Install dependencies (`python3-pil`, `ffmpeg`) and download `copyparty-sfx.py` into `~/copyparty/`:
   ```bash
   chmod +x copyparty/install_copyparty.sh
   ./copyparty/install_copyparty.sh
   ```
2. Edit your passwords and volumes:
   ```bash
   nano ~/copyparty/cfg.txt
   ```
3. Run a manual test to make sure everything loads cleanly:
   ```bash
   python3 ~/copyparty/copyparty-sfx.py -c ~/copyparty/cfg.txt
   ```
4. Enable it as a `systemd` service bound to `/mnt/Disk2` (starts automatically whenever the drive is connected; make sure `User=` matches your Pi username):
   ```bash
   sudo cp copyparty/copyparty.service /etc/systemd/system/
   sudo systemctl daemon-reload
   sudo systemctl enable --now copyparty
   sudo systemctl status copyparty
   ```

---

## 3. Remote Downloader (Browser to Pi)
Send video links (`yt-dlp`) or direct file links (`aria2c`) from your browser clipboard straight to your Raspberry Pi using `Ctrl + Alt + S`.

### Server Setup (Raspberry Pi)
1. Install `aria2`, `ffmpeg`, standalone `yt-dlp`, create `Pending_downloads` folders, and schedule `yt-dlp` auto-updates on reboot:
   ```bash
   chmod +x remote_downloader/install_downloader.sh
   ./remote_downloader/install_downloader.sh
   ```
2. Enable the `systemd` service bound to `/mnt/Disk2` (make sure `User=` matches your Pi username):
   ```bash
   sudo cp remote_downloader/remote_downloader.service /etc/systemd/system/
   sudo systemctl daemon-reload
   sudo systemctl enable --now remote_downloader
   sudo systemctl status remote_downloader
   ```
3. *(Optional)* Check live download logs or verify the last `yt-dlp` auto-update:
   ```bash
   journalctl -u remote_downloader -f
   cat /var/log/yt-dlp-update.log
   ```

### Client Setup (PC / Browser)
1. Install the **Tampermonkey** browser extension.
2. Create a new script and paste the contents of `remote_downloader/tampermonkey.user.js`.
3. Update `PI_URL` with your Raspberry Pi's static IP, and set `DEST` to `'admin'` or `'public'` (must match a key in `downloader.py`).
4. Copy any link (`Ctrl + C`) and press `Ctrl + Alt + S` to send it to the Pi.

---

## 4. Optional Modules (Under Construction)
- `yt_backup/`: Automated music and video playlist backups on boot. *(WIP)*
