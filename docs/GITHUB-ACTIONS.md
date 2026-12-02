# Building the WOLFR OS ISO with GitHub Actions

The repository ships a GitHub Actions workflow that builds the ISO on a Debian 13
container running on an Ubuntu runner. No local Debian host is required.

Workflow: [`.github/workflows/build-iso.yml`](../.github/workflows/build-iso.yml)

## Trigger a build

1. Open the **Actions** tab of the repository.
2. Select **Build WOLFR OS ISO** in the left sidebar.
3. Click **Run workflow**, choose the `main` branch, and confirm.

Tags matching `v*` also start a build automatically:

```bash
git tag v1.0.0
git push origin v1.0.0
```

## What the workflow does

1. Frees disk space on the runner (Android SDK, .NET, GHC, hosted toolcache,
   Docker cache). A KDE live-build needs roughly 20 GB.
2. Builds the `buildenv/Dockerfile` image: Debian 13 with `live-build`,
   `debootstrap`, syslinux, GRUB, `xorriso`, `squashfs-tools`, etc.
3. Runs `build/build.sh --workdir /build-wd --output-dir /out` inside a
   privileged container, so `debootstrap`, `chroot` and loop devices work.
4. Uploads `wolfr-os-1.0-amd64.iso` and its `.sha256` as the
   `wolfr-os-1.0-amd64-iso` artifact (7-day retention).

## Download the ISO

### Web UI

Open the finished run, scroll to **Artifacts**, and download
`wolfr-os-1.0-amd64-iso.zip`.

### GitHub CLI

```bash
gh run list --workflow=build-iso.yml --limit=1
gh run download <run-id> -n wolfr-os-1.0-amd64-iso -D ./out
cd out && sha256sum -c wolfr-os-1.0-amd64.iso.sha256
```

## Notes and limits

- The runner is ephemeral; artifacts are the only build output. Download them
  before the 7-day retention expires.
- Secure Boot is disabled (`--uefi-secure-boot disable`). BIOS and UEFI boot
  both work; for Secure Boot, sign the ISO's GRUB/EFI binaries yourself.
- A build typically takes 30-90 minutes depending on runner and mirror speed.
- Re-run a failed job from the Actions UI after fixing the reported step.
