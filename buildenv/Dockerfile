# WOLFR OS build environment — Debian 13 + live-build
# usage:
#   docker build -t wolfr-build -f buildenv/Dockerfile .
#   docker run --privileged --rm -v "$PWD":/wolfr -v iso-out:/out wolfr-build
FROM debian:trixie

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        live-build debootstrap git ca-certificates \
        syslinux syslinux-common syslinux-efi isolinux \
        grub-common grub-pc-bin grub-efi-amd64-bin \
        xorriso mtools dosfstools squashfs-tools \
        rsync parted gdisk zstd xz-utils file wget curl && \
    apt-get clean && rm -rf /var/lib/apt/lists/*

COPY . /wolfr
WORKDIR /wolfr

VOLUME /out
CMD ["bash", "-c", "build/build.sh --workdir /build-wd --output-dir /out"]
