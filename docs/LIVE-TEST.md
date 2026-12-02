# Try WOLFR OS without installing

The WOLFR OS ISO is a complete live system. You can test the desktop, sound,
Wi-Fi, Bluetooth, graphics, Android tooling and the privacy defaults before
touching a disk. **No installer runs automatically.**

## 1. Make the USB stick

```bash
sha256sum -c wolfr-os-1.0-amd64.iso.sha256
sudo dd if=wolfr-os-1.0-amd64.iso of=/dev/sdX bs=4M status=progress oflag=sync
```

Replace `/dev/sdX` with the whole USB device, not a partition. This erases the
stick. On Windows use Rufus in DD mode; on macOS use `dd` or Etcher.

## 2. Boot the live session

Open the firmware boot menu (usually F12/F10/F8/Esc) and choose the USB stick.
The WOLFR boot menu offers:

| Entry | Use it when |
|---|---|
| **Try WOLFR OS Live** | normal test; Plasma autologin |
| **Try WOLFR OS Live (safe graphics)** | black screen, flicker, or GPU driver trouble |

Secure Boot must be disabled for this ISO (`uefi-secure-boot disable` in the
build). Re-enable it after testing if you need it for another OS.

Plasma starts automatically as the user `wolfr`. The live password, if an
administrator prompt appears, is `live`.

## 3. Run the live test

Open **WOLFR OS Live Test** from the desktop or the application menu. It is
read-only and reports:

- CPU, RAM, swap and zram
- GPU, display resolution and session type
- PipeWire/PulseAudio devices and sound server
- NetworkManager devices, default route, Wi-Fi/Bluetooth radios
- disks and mount points
- battery, UEFI/BIOS and Secure Boot state
- local DNS, firewall, AppArmor and automatic-update services

Terminal equivalent:

```bash
wolfr-live-test --check
```

If the report looks right, try the things you care about: play a video, connect
headphones, join Wi-Fi, pair a Bluetooth device, open Dolphin, launch Firefox.

## 4. Install only when ready

Choose **Install WOLFR OS** on the desktop or in the application menu. Calamares
opens with WOLFR branding. The installer supports:

- guided or manual partitioning
- full-disk encryption (LUKS1 by default so GRUB can unlock `/boot`)
- your own username and a strong password (minimum 12 characters)
- optional automatic login (off by default)
- the WOLFR `home` firewall profile on first boot

The live session is ephemeral: documents, settings, packages and Wi-Fi
passwords are lost at shutdown. Copy anything you want to keep to another
disk before rebooting. There is no persistence partition in this release.

## Troubleshooting

| Symptom | Try |
|---|---|
| Black screen or stuck graphics | reboot, choose **Try WOLFR OS Live (safe graphics)** |
| No Wi-Fi | check `rfkill list`; some laptops need `iwlwifi`/`rtw88` firmware from the non-free firmware packages already included |
| No sound | run `wpctl status` or `pactl info`; PipeWire is enabled per user |
| Installer asks for a password | enter `live` |
| Secure Boot refuses the stick | disable Secure Boot in firmware, or use another machine |
| Very old 32-bit PC | not supported; this ISO is amd64/UEFI+BIOS |

## What is live-only

The live session creates narrow passwordless sudo rules for Calamares, the
firewall switcher and the update opt-out. They are written at boot and are not
part of the installed system. The installed system uses normal PolicyKit/sudo
authentication and the password you chose in Calamares.
