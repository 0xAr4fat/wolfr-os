# WOLF 1.0.1

WOLF is a Debian 13 (trixie) based, privacy-first desktop Linux distribution.
It ships a KDE Plasma 6 desktop restyled to feel like a modern GNOME-style
shell, a Calamares installer, live boot, and a single monochrome wolf brand
mark that is used from GRUB to the login screen and the animated wallpaper.

## The WOLF look

| Where | What you see |
|---|---|
| Boot menu (GRUB / isolinux) | Matte black menu, white wolf mark, `WOLF 1.0.1` |
| Boot splash (Plymouth) | Animated wolf: pulsing mark, rotating roar ring, wordmark, progress |
| Login (SDDM) | Wolf logo + rotating halo, `WOLF 1.0.1` footer, matte black card |
| Session splash (KSplash) | Zooming backdrop, spinning ring, tracked `WOLF` wordmark |
| Desktop | Animated `org.wolf.roaring` wallpaper: breathing wolf, expanding roar rings, embers |
| Panel | GNOME-style slim top bar (launcher, app menu, tray, clock) + floating bottom dock |
| Windows | Breeze with full Plasma animations (scale, fade, magic lamp, slide) |
| Terminal | `WOLF` Konsole profile: JetBrains Mono on `#0B0B0C`, mono prompt, wolf ASCII banner |
| Files | Dolphin with WOLF title bar, 96 px previews, "Open WOLF Terminal Here" action |
| Settings | WOLF Settings control center (wolf header, matte black) + themed System Settings |
| Installer | Calamares with the WOLF welcome, slides and sidebar |

Palette: ink `#08090A`, matte `#0E0F11`, panel `#141518`, white `#F4F6F8`,
silver `#B9C2CC`, steel `#79828C`, amber `#E3A64B`, danger `#E06C75`.

## Project layout

```text
build/
  build.sh                     # ISO build script (live-build)
  config/
    package-lists/             # chroot package lists
    hooks/live/                # chroot hooks (branding, hardening, Calamares)
    includes.chroot/           # files copied into the live filesystem
      usr/share/plasma/look-and-feel/org.wolf.desktop   # L&F, splash, layout
      usr/share/plasma/wallpapers/org.wolf.roaring      # animated wallpaper
      usr/share/sddm/themes/wolf                        # login screen
      usr/share/plymouth/themes/wolf                    # boot splash
      usr/share/grub/themes/wolf                        # boot menu
      usr/share/icons/Wolf, usr/share/color-schemes     # icons + colours
      usr/share/wolf/calamares                          # installer branding
    bootloaders/               # bootloader templates
src/wolf-branding/generate-assets.py   # regenerates every PNG/JPG/SVG asset
logo/wolf-os.svg, logo/wolf-os-white.svg
docs/                          # build, live-test and CI guides
```

## Build

```bash
# GitHub Actions: Actions -> "Build WOLF ISO" -> Run workflow
# or locally on Debian 13:
sudo ./build/build.sh
```

Details: [docs/BUILD.md](docs/BUILD.md),
[docs/GITHUB-ACTIONS.md](docs/GITHUB-ACTIONS.md),
[docs/LIVE-TEST.md](docs/LIVE-TEST.md).

## Branding assets

Every bitmap in the tree is generated from `logo/wolf-os-white.svg`:

```bash
python3 src/wolf-branding/generate-assets.py
```

It rewrites the wallpapers, Plymouth frames, SDDM art, GRUB art, KSplash art,
Calamares slides, the Wolf icon theme and the fastfetch wolf ASCII art.

## Tools

| Tool | Purpose |
|---|---|
| `wolf-terminal` | Konsole with the WOLF profile |
| `wolf-files` | Dolphin with WOLF defaults |
| `wolf-settings` | Control center (firewall, privacy, updates, appearance) |
| `wolf-firewall` / `wolf-firewall-gui` | nftables profiles: home, work, public, paranoid |
| `wolf-update` | Manual/automatic security updates |
| `wolf-firstboot` | First-login wizard (installed systems only) |
| `wolf-live-test` | Read-only live hardware check |
| `wolf-sdk` | Android SDK manager (emulator blocked by policy) |
| `wolf-desktop-apply` | Re-applies the WOLF layout/theme on first login |

## Verification status

Checked in this environment: shell syntax (`bash -n`), Python syntax
(`py_compile`), JSON validity, QML lint (`qmllint`), JavaScript syntax, and
that every generated PNG/JPG loads. A full `lb build` and a real boot test
still have to happen on the CI runner and on hardware.

## License

See repository files for licensing details. WOLF components are intended for
GPL-compatible distribution unless noted otherwise.
