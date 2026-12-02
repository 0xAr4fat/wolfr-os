# WOLF — Full Project Plan

**Debian-based · Privacy-first · Low-RAM · Security-hardened · Full GUI · Android development platform (real devices, no emulator)**

> **Status:** the full build tree is implemented: live/install ISO configuration,
> WOLF branding, Plasma defaults, Calamares installer, firewall profiles,
> privacy hardening, PipeWire audio, printing, Android SDK bootstrap and the
> read-only live test. The ISO itself still has to be compiled on Debian 13
> (or the Docker/GitHub Actions builder) and hardware-tested.
>
> **Not in 1.0.1:** signed Secure Boot chain, persistent live mode, XFCE/GNOME
> spins, in-tree `.deb` packages. Those are roadmap items, not shipped claims.

---

## 1. Vision

WOLF is a Debian GNU/Linux distribution for people who want:

1. **Privacy by default** — nothing phones home, DNS stays local, browsers are hardened, identities are not leaked.
2. **Low resource usage** — a full modern GUI that idles under ~1 GB RAM and stays fast on old/low-end hardware.
3. **Security as a product feature** — a strict default-deny firewall, hardened kernel, AppArmor everywhere, encrypted disks out of the box.
4. **An Android development workstation** — adb/fastboot/Gradle ready for *real devices*; scrcpy is optional via Flatpak. The Android emulator is deliberately excluded.

**Measurable targets**

| Target | Value |
|---|---|
| Idle RAM (KDE Plasma session, no apps) | ≤ 1.2 GB |
| Boot to desktop (SSD) | ≤ 30 s |
| ISO size | ≤ 3.5 GB |
| Live session → installed system | identical behavior |
| Outbound connections at idle | ≤ 5 known endpoints (documented) |

---

## 2. Brand (DONE)

- [x] `logo/wolf-os.svg` — the wolf mark, traced from the original artwork, black
- [x] `logo/reference.jpg` — source artwork (recovered from Trash)
- [x] `logo/rebuild.py` — regenerates the SVG from the reference
- [x] `logo/wolf-os-white.svg` — mono white variant (dark boot splash)
- [x] PNG exports: 512/256/128/64/48/32/16 px + square app icon (`generate-assets.sh`)
- [x] Wordmark lockups in GRUB, Plymouth, SDDM, KSplash, Calamares

**Color system**

| Use | Color |
|---|---|
| Mark (light surfaces) | `#000000` |
| Mark (dark surfaces) | `#FFFFFF` |
| Accent (menus, highlights) | steel blue `#2F6690` |
| Error/danger | `#B03030` |

---

## 3. Technical foundation

- **Base:** Debian 13 (trixie) stable, amd64; live-build toolchain.
- **Kernel:** Linux signed kernel; linux-hardened patches evaluated (hardening sysctls first, patched kernel as optional metapackage).
- **Build system layout**

```
WOLF/
├── logo/                    # brand assets (done)
├── build/
│   ├── build.sh             # one-command ISO build (supports --workdir)
│   ├── config/
│   │   ├── package-lists/   # wolf-desktop.list, wolf-security.list,
│   │   │                    # wolf-android.list, wolf-dev.list
│   │   ├── hooks/           # chroot hooks: hardening, branding, defaults
│   │   ├── includes.chroot/ # /etc defaults, firewall rules, profiles
│   │   └── includes.installer/
│   └── local-repo/          # wolf-* packages built from src/
├── src/
│   ├── wolf-firewall/     # nftables profile manager + GUI
│   ├── wolf-firstboot/    # onboarding: privacy choices, firewall profile
│   ├── wolf-desktop/      # metapackage (ties the system together)
│   └── wolf-branding/     # plymouth/grub/lightdm themes, wallpapers
└── PLAN.md
```

- **Repos:** base on Debian main only; WOLF packages in `local-repo` (signed), merged into the ISO.
- **No non-free firmware question:** include non-free-firmware for Wi-Fi/GPU so hardware just works.

---

## 4. Desktop (KDE Plasma — default)

- **KDE Plasma 6 (X11 default, Wayland selectable)** — the flagship desktop: modern, polished, deeply customizable.
  - SDDM greeter, branded with the wolf mark
  - **Low-RAM tuning baked in:** Baloo file indexing **off** by default, animation duration reduced, memory-conscious compositing settings
  - Single panel layout, dark/light WOLF themes, Kickoff menu preconfigured
- **Privacy tuning for Plasma:** tracker/baloo disabled, KDE telemetry (UserFeedback) **off**, no online-accounts integration preinstalled
- **Core applications** (KDE stack, all configurable):
  - Firefox ESR (hardened — see §5) as default browser (lighter than Konqueror alternatives)
  - Dolphin, Kate, Ark, Gwenview, Okular
  - Thunderbird (optional metapackage)
  - LibreOffice (optional metapackage — excluded from base ISO)
- **Power:** powerdevil + TLP on laptops for battery/thermals.
- Everything shipped as the `wolf-desktop` metapackage so updates are atomic.
- **Alternative desktops** (optional metapackages on the same hardened base):
  - `wolf-xfce` — XFCE 4 spin for ultra-low-RAM hardware (~450–700 MB idle)
  - `wolf-gnome` — GNOME spin for users who prefer it

---

## 5. Privacy layer (defaults, no user action required)

| Area | Default |
|---|---|
| Telemetry | popularity-contest **off**, no crash reporting, no auto-reporting |
| DNS | `unbound` local resolver (root-served, cached); no cloud DNS leaks |
| DNS fallback | none — local `unbound` only; no silent cloud DNS fallback |
| Browser | Firefox: strict tracking protection, uBlock Origin, geolocation.prompt, telemetry off, Pocket off, DuckDuckGo default |
| MAC addresses | randomized per connection (NetworkManager + macchanger) |
| Hostname | neutral (`localhost`), no username leak on network |
| Time | no NTP vendor leakage; pool servers only, time-zone not broadcast |
| Services | audit list shipped; everything non-essential disabled at build |
| Tor | optional one-toggle Tor gateway (off by default) |
| Clipboard/metadata | exiftool available; no cloud sync clients preinstalled |

---

## 6. Security baseline ("high firewall, high security device")

### Firewall — `wolf-firewall`
- **nftables**, default-deny inbound, stateful outbound.
- GUI (`wolf-firewall-gui`, KDE `kdialog`) + CLI; lives in `src/wolf-firewall/`.
- **Profiles:** Home · Work · Public · **Paranoid** (all inbound drop, Samba/discovery off, kill-switch for VPN).
- Profiles ship in `/usr/share/wolf/firewall/*.nft`; the active profile is copied to `/etc/nftables.conf` and reloaded atomically with `nft -f`.
- IPv6 enabled with the same policy (no accidental dual-stack holes).

### System hardening
- **LUKS full-disk encryption** offered and pre-checked in Calamares (LUKS1 by default so GRUB can unlock `/boot`).
- **AppArmor** enforce mode, all shipped profiles + Docker/Chromium/Firefox profiles.
- **Sysctl hardening:** `kptr_restrict=2`, `dmesg_restrict=1`, `kernel.unprivileged_bpf_disabled=1`, SYN cookies, `rp_filter=1`, `tcp_syncookies=1`, ASLR maximized, core dumps off.
- **firejail** sandboxes for Firefox and risky apps.
- **unattended-upgrades** — Debian security repo only, auto-applied.
- sshd **not installed** by default; installs only via the dev metapackage, then deny-by-default.
- Secure Boot is disabled for this unsigned build (`--uefi-secure-boot disable`); a signed shim/kernel chain is future release work.
- Optional `wolf-security-tools`: auditd, Lynis, rkhunter, usbguard (device allow-listing).

---

## 7. Android development platform (real devices, no emulator)

| Component | Delivery |
|---|---|
| OpenJDK 21 | Debian package |
| adb + fastboot (platform-tools) | Debian package |
| Android cmdline-tools + SDK basics | `wolf-dev-android` metapackage (downloads at install-time, pinned versions) |
| Gradle | pinned distribution, configured with the SDK |
| scrcpy | Flatpak (`com.github.rom1v.scrcpy`) — not a Debian 13 package |
| udev rules | shipped so any plugged phone is instantly usable |
| sdkmanager wrapper | `wolf-sdk` CLI: installs platforms/build-tools **except emulator & system-images** (policy-enforced) |
| Android Studio | optional metapackage, **emulator components stripped by policy** |

**Policy:** the emulator is excluded at every layer — package lists, the `wolf-sdk` wrapper, and a post-install check. Real-device testing (scrcpy + adb) is the documented path.

---

## 8. Branding integration (logo everywhere)

| Touchpoint | Asset |
|---|---|
| GRUB menu | dark background + wolf mark, WOLF title |
| Plymouth boot splash | mark fade-in (theme `plymouth-theme-wolf`) |
| SDDM greeter | mark + wordmark |
| Desktop | default wallpapers (dark/light) with subtle mark watermark |
| Icons | `hicolor` sizes 16–512 |
| `/etc/os-release` | `NAME="WOLF"`, `ID=wolf`, `PRETTY_NAME="WOLF 1.0.1"`, `HOME_URL=` |
| KDE About | logo + version dialog |
| Firefox | custom start page with the mark |
| First boot | `wolf-firstboot` wizard: privacy tour, firewall profile pick, update choice |

---

## 9. Installer

- **Calamares** (branded with the mark/wordmark).
- Guided partitioning: **erase + LUKS1** (encryption pre-checked) · manual mode · keep-OS dual-boot.
- User setup creates a strong password; the first-boot wizard chooses the firewall profile and confirms automatic security updates.
- Live session and installed system share the same packages; the installer is live-only and creates no persistence.

---

## 10. QA / test matrix

| Test | Pass criteria |
|---|---|
| Boot: UEFI + Legacy BIOS, VM + bare metal | reaches desktop, no firmware errors |
| RAM probe (4 GB VM) | Plasma idle ≤ 1.2 GB, UI fluid |
| Install: encrypted + plain | completes, boots, same hardening verified by script |
| Firewall | external scan shows no open ports; profile switch atomic |
| Privacy audit | idle ≤ 5 documented endpoints; Baloo/tracker/KDE feedback off; no telemetry flows |
| Android workflow | plug phone → adb visible → Gradle builds; scrcpy via Flatpak if desired |
| Updates | unattended security upgrade applies without breaking GUI |

---

## 11. Release process

1. `build.sh` → `wolf-os-<ver>-amd64.iso`
2. SHA256SUMS + GPG-signed release notes
3. Changelog generated from git tags
4. Targets: GitHub Releases first, mirrors later

---

## 12. Milestones

| # | Milestone | Status |
|---|---|---|
| 0 | Brand assets (mark, variants, icons, wallpapers) | done |
| 1 | live-build scaffold and ISO configuration | done in tree; ISO compile pending |
| 2 | KDE Plasma GUI ISO (RAM target measured on hardware) | configured |
| 3 | Privacy layer + firewall manager | done |
| 4 | Security baseline (LUKS/AppArmor/sysctls/firejail) | done |
| 5 | Android dev platform (no-emulator policy) | done |
| 6 | Full branding pass (GRUB/Plymouth/SDDM/KSplash/wallpaper/panel/terminal/files/settings) | done for 1.0.1 |
| 7 | Calamares + firstboot wizard + live test | done |
| 8 | WOLF 1.0.1 release | code complete; ISO build by CI, hardware QA pending |

---

## 13. Risks & mitigations

| Risk | Mitigation |
|---|---|
| Disk space for builds (~15–20 GB needed; **5.1 GB free now**) | build to external drive / another partition via `build.sh --workdir`; or free more space |
| System-level caches need sudo (apt cache, journal, snap revisions) | run the provided cleanup commands with sudo when available |
| Secure Boot on some boards | document shim/signing path; test on real hardware |
| NVIDIA GPUs on low RAM | ship `nouveau` defaults + documented proprietary-driver option |
| Android SDK download size at install | pin minimal SDK set; make Studio fully optional |

---

## 14. Machine cleanup — done today (Android untouched)

| Cleaned | Freed |
|---|---|
| `~/.cache` (tracker3, chrome, mozilla, Shelly, pip, thumbnails, misc) | ~2.0 GB |
| `~/.npm` (_cacache, _logs, _npx) | ~2.5 GB |
| `~/go/pkg/mod` (Go module cache) | ~3.1 GB |
| `~/.cargo/registry` + `~/.cargo/git` (Rust caches) | ~62 MB |
| **Total** | **~3.3 GB → free space 1.8 GB → 5.1 GB** |

**Kept (per your instruction — Android/mobile):** `~/.gradle` (15 GB), `~/Android` (13 GB), `~/.android` (5.5 GB), `flutter_sdk`, `flutter_local`, `firebase`, `ms-playwright` (powers this environment's browser), `~/.m2`.

**Needs sudo (run yourself when convenient):**
```bash
sudo apt clean                          # .deb archives
sudo journalctl --vacuum-size=50M       # old logs
sudo snap set system refresh.retain=2   # old snap revisions
```