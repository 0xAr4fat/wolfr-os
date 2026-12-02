# Building WOLFR OS

Three ways to turn this tree into `wolfr-os-1.0-amd64.iso`. All need **~20 GB free** somewhere.

---

## Option A — GitHub Actions (recommended, zero local setup)

Push this repository to GitHub, then:

1. Open the repo → **Actions** → **Build WOLFR OS ISO** → **Run workflow**
2. Wait ~40–60 min
3. Download the artifact `wolfr-os-1.0-amd64-iso` (ISO + SHA256)

The workflow file is already here: `.github/workflows/build-iso.yml`.
It runs on `workflow_dispatch` (manual button) and automatically on `v*` tags.

## Option B — Docker (on any machine with Docker/Podman)

```bash
docker build -t wolfr-build -f buildenv/Dockerfile .
docker run --privileged --rm -v "$PWD":/wolfr -v "$HOME/wolfr-iso":/out wolfr-build
# ISO lands in ~/wolfr-iso/
```

`--privileged` is required: the build uses `chroot` and `debootstrap` internally.

## Option C — Debian 13 host or VM (fastest, native)

On a Debian 13 machine (or a VM with ≥ 20 GB free disk):

```bash
sudo apt install live-build debootstrap
sudo ./build/build.sh                          # build in-tree
sudo ./build/build.sh --workdir /mnt/usb/wd    # or build on external media
```

## After the build

```bash
sha256sum -c wolfr-os-1.0-amd64.iso.sha256
# write to USB (replace sdX — this erases the stick!):
sudo dd if=wolfr-os-1.0-amd64.iso of=/dev/sdX bs=4M status=progress oflag=sync
```

Boot the stick → **Try WOLFR OS Live** → live Plasma desktop. The **WOLFR OS
Live Test** app checks hardware and privacy read-only. When ready, choose
**Install WOLFR OS** (Calamares; encryption is offered and pre-selected, LUKS1
by default for GRUB compatibility). See [LIVE-TEST.md](LIVE-TEST.md).

## Verify the result

| Check | How |
|---|---|
| No telemetry at idle | `ss -tunap` — only unbound (loopback) + DHCP/NTP |
| Firewall active | `sudo nft list ruleset` — policy drop on input |
| Auto-updates | `systemctl status unattended-upgrades` |
| Hardening applied | `sysctl kernel.kptr_restrict` → 2 |
| Android dev | plug phone → `adb devices`; install scrcpy via Flatpak if needed |
| Emulator blocked | `wolfr-sdk install emulator` → policy refusal |
| Live test | `wolfr-live-test --check` (live session only) |
