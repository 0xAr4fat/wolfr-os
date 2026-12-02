# WOLFR OS

WOLFR OS is a Debian-based, privacy-focused desktop Linux distribution with a KDE Plasma desktop, live boot support, a Calamares installer, and WOLFR-branded tools.

## Highlights

- **Live boot + installer**: Boot the ISO live, test hardware, then install with Calamares.
- **KDE Plasma desktop**: WOLFR-dark themed Plasma session with branded wallpaper, SDDM, KSplash, and Plymouth.
- **WOLFR Terminal**: Branded terminal launcher (Konsole + WOLFR profile), custom prompt, and fastfetch config.
- **WOLFR Files**: Branded file manager experience built on Dolphin with tuned defaults and user places.
- **WOLFR Settings**: Lightweight PyQt6 control center for firewall, privacy, updates, appearance, and system tools.
- **Privacy & security defaults**: nftables firewall profiles, MAC randomization, AppArmor, DNS privacy, and manual updates by default.
- **WOLFR tools**: `wolfr-firewall`, `wolfr-firewall-gui`, `wolfr-firstboot`, `wolfr-live-test`, `wolfr-sdk`, `wolfr-update`, `wolfr-settings`, `wolfr-terminal`.

## Project layout

```text
build/
  build.sh                  # main ISO build script
  config/
    package-lists/          # chroot package lists
    hooks/live/             # live-build chroot hooks
    includes.chroot/        # files copied into the live filesystem
    bootloaders/            # bootloader config
docs/
  LIVE-TEST.md              # live boot and hardware test guide
src/
  wolfr-branding/           # branding asset helpers
```

## Build

Build locally on Debian 13 with `sudo ./build.sh`, or run the GitHub Actions
workflow (`.github/workflows/build-iso.yml`) from the Actions tab. See
[docs/GITHUB-ACTIONS.md](docs/GITHUB-ACTIONS.md) for details and ISO download
instructions.

### Local build


> Building requires Debian/Ubuntu with live-build and enough disk space (~25 GB free recommended).

```bash
cd build
sudo ./build.sh
```

Output ISO is written to `build/out/` (or the path configured by the build script).

## Live boot

The ISO boots a live WOLFR session with the `wolfr` user. From the live desktop you can:

- Run **WOLFR Live Test** to validate hardware and privacy basics.
- Launch **Install WOLFR OS** to start the Calamares installer.
- Use **WOLFR Terminal**, **WOLFR Files**, and **WOLFR Settings**.

See [docs/LIVE-TEST.md](docs/LIVE-TEST.md) for details.

## Custom components

| Component | Implementation | Notes |
|---|---|---|
| WOLFR Terminal | `wolfr-terminal.desktop` + Konsole WOLFR profile + `.bashrc` + fastfetch | Branded terminal experience on top of Konsole |
| WOLFR Files | `wolfr-files.desktop` + Dolphin defaults + user places | Branded file manager experience on top of Dolphin |
| WOLFR Settings | `/usr/local/bin/wolfr-settings` (PyQt6) | Control center for firewall/privacy/updates/appearance |

## Verification status

In this environment I verified:

- Shell script syntax with `bash -n` on hooks and `wolfr-*` shell tools.
- Python syntax with `python3 -m py_compile` for `wolfr-settings`.
- Presence of key live-build, Calamares, theme, and desktop config files.

I could **not** run a full `lb build` or boot the generated ISO in this sandbox. A real build/boot test should be done on a Debian/Ubuntu host with live-build, sudo, and sufficient disk.

## License

See repository files for licensing details. WOLFR OS components are intended for GPL-compatible distribution unless noted otherwise.