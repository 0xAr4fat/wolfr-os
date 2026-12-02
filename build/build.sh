#!/bin/bash
# ============================================================================
# WOLF 1.0.1 - one-command ISO builder
#
#   sudo ./build.sh                     build the ISO (needs ~25 GB free)
#   sudo ./build.sh --workdir /mnt/usb  build on an external drive/partition
#   sudo ./build.sh --output-dir /mnt/usb/iso  write the finished ISO there
#   sudo ./build.sh --clean             wipe generated build state
#
# Requirements: Debian 13 (trixie) host or Debian 13 container/VM,
#               live-build + debootstrap installed.
# ============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
CONFIG_SRC="$PROJECT_DIR/build/config"
WORKDIR=""
OUTPUT_DIR=""
DO_CLEAN=0
NEED_GB=20
OUTPUT_NEED_GB=5
ISO_NAME="wolf-os-1.0.1-amd64.iso"

usage() {
    sed -n '2,12p' "$0"
}

parse_args() {
    while [ $# -gt 0 ]; do
        case "$1" in
            --workdir) WORKDIR="${2:?--workdir needs a path}"; shift 2 ;;
            --output-dir) OUTPUT_DIR="${2:?--output-dir needs a path}"; shift 2 ;;
            --clean)   DO_CLEAN=1; shift ;;
            --help|-h) usage; exit 0 ;;
            *) echo "Unknown option: $1" >&2; usage >&2; exit 1 ;;
        esac
    done
    if [ -n "$WORKDIR" ]; then
        WORKDIR=$(readlink -m "$WORKDIR")
        case "$WORKDIR" in
            /|/home|/root|/usr|/etc|/var|/boot|/tmp|"$HOME"|"$PROJECT_DIR"|"$PROJECT_DIR/build"|"$PROJECT_DIR/build/config")
                echo "ERROR: refusing unsafe workdir: $WORKDIR" >&2
                echo "  Choose a dedicated directory, for example /mnt/usb/wolf-build." >&2
                exit 1
                ;;
        esac
    fi
    if [ -n "$OUTPUT_DIR" ]; then
        OUTPUT_DIR=$(readlink -m "$OUTPUT_DIR")
        case "$OUTPUT_DIR" in
            /|/proc|/sys|/dev|/run|/usr|/etc|/var|/boot|"$PROJECT_DIR/build/config")
                echo "ERROR: refusing unsafe output directory: $OUTPUT_DIR" >&2
                echo "  Choose a normal directory, for example /mnt/usb/iso." >&2
                exit 1
                ;;
        esac
    fi
    OUTPUT_DIR="${OUTPUT_DIR:-$PROJECT_DIR}"
}

check_space() {
    local label="$1" path="$2" need_gb="$3"
    local avail_kb avail_gib
    avail_kb=$(df -Pk "$path" 2>/dev/null | awk 'NR==2 {print $4}')
    if [ -z "$avail_kb" ]; then
        echo "ERROR: cannot read free space for $path" >&2
        exit 1
    fi
    avail_gib=$((avail_kb / 1024 / 1024))
    if [ "$avail_gib" -lt "$need_gb" ]; then
        echo "ERROR: only ${avail_gib} GiB free for ${label} at $path - needs ~${need_gb} GiB." >&2
        echo "  Options:" >&2
        echo "   1. use an external drive: sudo $0 --workdir /mnt/usb/wolf-build --output-dir /mnt/usb/iso" >&2
        echo "   2. free more disk space, then retry" >&2
        exit 1
    fi
    echo "Space check OK: ${label} has ${avail_gib} GiB free (${path})."
}

check_host() {
    if [ "$(id -u)" -ne 0 ]; then
        echo "ERROR: run as root (live-build needs it): sudo $0 $*" >&2
        exit 1
    fi
    command -v lb >/dev/null 2>&1 || {
        echo "ERROR: live-build is not installed." >&2
        echo "  sudo apt install live-build debootstrap" >&2
        exit 1
    }
    command -v debootstrap >/dev/null 2>&1 || {
        echo "ERROR: debootstrap is not installed: sudo apt install debootstrap" >&2
        exit 1
    }
    if [ -r /etc/os-release ]; then
        # shellcheck disable=SC1091
        . /etc/os-release
        if [ "${ID:-}" != "debian" ]; then
            echo "ERROR: build on Debian 13 (trixie), not ${PRETTY_NAME:-this host}." >&2
            echo "  Use a Debian 13 VM, the buildenv/Dockerfile image, or GitHub Actions." >&2
            exit 1
        fi
    fi
    if [ -n "$WORKDIR" ]; then
        mkdir -p "$WORKDIR" || {
            echo "ERROR: cannot create workdir: $WORKDIR" >&2
            exit 1
        }
    fi
    mkdir -p "$PROJECT_DIR/build" "$OUTPUT_DIR" 2>/dev/null || {
        echo "ERROR: cannot create build/output directories." >&2
        exit 1
    }

    local work_path="${WORKDIR:-$PROJECT_DIR/build}"
    local work_dev out_dev
    work_dev=$(stat -c %d "$work_path")
    out_dev=$(stat -c %d "$OUTPUT_DIR")
    if [ "$work_dev" = "$out_dev" ]; then
        # The completed ISO is copied next to the build tree, so one
        # filesystem must hold both at the same time.
        check_space "build + output" "$work_path" "$((NEED_GB + OUTPUT_NEED_GB))"
    else
        check_space "build" "$work_path" "$NEED_GB"
        check_space "output" "$OUTPUT_DIR" "$OUTPUT_NEED_GB"
    fi
}

clean_build() {
    if [ -n "$WORKDIR" ]; then
        if [ ! -f "$WORKDIR/.wolf-build" ]; then
            echo "ERROR: refusing to delete $WORKDIR" >&2
            echo "  It is not a WOLF build directory (missing .wolf-build marker)." >&2
            exit 1
        fi
        rm -rf -- "$WORKDIR"
        echo "workdir cleaned: $WORKDIR"
    else
        cd "$PROJECT_DIR/build"
        lb clean --purge >/dev/null 2>&1 || rm -rf image chroot binary rootfs cache .build 2>/dev/null || true
        echo "default workdir cleaned"
    fi
    exit 0
}

prepare_workdir() {
    local dir="$1"
    mkdir -p "$dir"
    if [ "$(readlink -f "$dir")" = "$(readlink -f "$PROJECT_DIR/build")" ]; then
        return 0
    fi
    if [ ! -f "$dir/.wolf-build" ] && [ -n "$(ls -A "$dir" 2>/dev/null)" ]; then
        echo "ERROR: $dir is not empty and is not a WOLF build directory." >&2
        echo "  Use an empty directory or a directory previously created by this script." >&2
        exit 1
    fi
    : > "$dir/.wolf-build"
    echo "==> Copying WOLF config into $dir/config"
    rm -rf "$dir/config"
    cp -a "$CONFIG_SRC" "$dir/config"
}

configure_live_build() {
    lb config \
        --distribution trixie \
        --architecture amd64 \
        --archive-areas "main contrib non-free non-free-firmware" \
        --binary-image iso-hybrid \
        --bootloaders "syslinux grub-efi" \
        --uefi-secure-boot disable \
        --system live \
        --initsystem systemd \
        --debian-installer none \
        --source false \
        --image-name "wolf-os-1.0.1" \
        --iso-volume "WOLF_1.0.1" \
        --iso-application "WOLF 1.0.1" \
        --iso-publisher "WOLF Project; https://github.com/0xAr4fat/wolfr-os" \
        --bootappend-live "boot=live components quiet splash plymouth.enable=1 vt.global_cursor_default=0 apparmor=1 security=apparmor username=wolf hostname=wolf user-fullname=WOLF user-password=live user-default-groups=audio,cdrom,dip,floppy,video,plugdev,netdev,bluetooth,scanner,sudo" \
        --bootappend-live-failsafe "boot=live components quiet splash nomodeset plymouth.enable=1 vt.global_cursor_default=0 apparmor=1 security=apparmor username=wolf hostname=wolf user-fullname=WOLF user-password=live user-default-groups=audio,cdrom,dip,floppy,video,plugdev,netdev,bluetooth,scanner,sudo" \
        --apt-recommends false \
        --cache true \
        --chroot-filesystem squashfs
}

build_iso() {
    local dir="$1"
    cd "$dir"
    echo "==> Configuring live-build in $dir"
    prepare_workdir "$dir"
    configure_live_build
    echo "==> Building WOLF 1.0.1 (this takes a while)..."
    lb build
    local built=""
    for candidate in "$dir"/wolf-os-1.0.1-amd64.hybrid.iso "$dir"/wolf-os-1.0.1-amd64-amd64.hybrid.iso "$dir"/live-image-amd64.hybrid.iso; do
        if [ -f "$candidate" ]; then built="$candidate"; break; fi
    done
    if [ -z "$built" ]; then
        echo "ERROR: build finished but no ISO was produced." >&2
        exit 1
    fi
    local dest="$OUTPUT_DIR/$ISO_NAME"
    local tmp_iso="" tmp_sha=""
    cleanup_output() {
        if [ -n "$tmp_iso" ]; then rm -f -- "$tmp_iso"; fi
        if [ -n "$tmp_sha" ]; then rm -f -- "$tmp_sha"; fi
    }
    trap cleanup_output EXIT

    # Never overwrite a build artifact with itself. Copy through a temporary
    # name so an interrupted copy cannot leave a truncated ISO at the final
    # path, and check the destination filesystem immediately before copying.
    if [ "$(readlink -f "$built")" != "$(readlink -f "$dest")" ]; then
        check_space "output" "$OUTPUT_DIR" "$OUTPUT_NEED_GB"
        tmp_iso="${dest}.part.$$"
        rm -f -- "$tmp_iso"
        cp -f -- "$built" "$tmp_iso"
        sync
        mv -f -- "$tmp_iso" "$dest"
        tmp_iso=""
    fi

    tmp_sha="${dest}.sha256.part.$$"
    ( cd "$OUTPUT_DIR" && sha256sum "$ISO_NAME" > "${tmp_sha##*/}" )
    mv -f -- "$tmp_sha" "${dest}.sha256"
    tmp_sha=""
    trap - EXIT

    echo "==============================================================="
    echo " WOLF ISO: $dest"
    echo " SHA256:       ${dest}.sha256"
    echo "==============================================================="
}

main() {
    parse_args "$@"
    if [ "$DO_CLEAN" -eq 1 ]; then clean_build; fi
    check_host "$@"
    local dir="${WORKDIR:-$PROJECT_DIR/build}"
    build_iso "$dir"
}

main "$@"