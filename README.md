# hasta

Ground-up bootc OS image for Lorica — built directly on the upstream
`quay.io/fedora/fedora-bootc` base with the OGC kernel layered on top,
rather than inheriting a Bazzite/ucore base like the legion images do.

## Why

Learning project: own every step of the image-building process —
Containerfile, CI, image storage, boot/rollback plumbing — with a small
target (Lorica) instead of the whole fleet.

## Structure

- `Containerfile` — bootc image: fedora-bootc 44 base, OGC kernel RPMs
  fetched at build time, KDE Plasma (Wayland) session + PLM (plasma-login-manager), and an
  optional test harness baked behind `LUMO_TEST_HARNESS=1`.
- `.github/workflows/build-image.yaml` — builds `:test` (harness) and
  `:latest` (clean release) on every push to `main`, asserts the session
  stack, pushes both to GHCR on green.
- `justfile` — local helpers (build, lint, check, export a tarball for a VM).
- `build_files/lumo-test-key.pub` — pubkey baked into the test harness
  for VM interrogation over SSH.

## Tags

- `ghcr.io/zachrielforever/hasta:latest` — clean release, no test users.
- `ghcr.io/zachrielforever/hasta:test` — adds user `lorica` (password
  `lorica`), sshd with the Lumo key, and PLM autologin for VM rounds.

## Boot / test flow

Convert to a bootable disk and run it in a VM:

```
sudo podman run --rm --privileged --security-opt label=type:unconfined_t \
  -v /var/lib/containers/storage:/var/lib/containers/storage \
  -v ./output:/output \
  quay.io/centos-bootc/bootc-image-builder:latest --type qcow2 --rootfs ext4 \
  ghcr.io/zachrielforever/hasta:test
```

Then boot the qcow2 under qemu and watch the serial console (kernel
banner proves the OGC kernel). Over SSH (port-forwarded or tailnet),
`systemctl status plasmalogin plasma` verifies the graphical session.

Later, rebase real hardware onto the pushed image:

```
bootc switch ghcr.io/zachrielforever/hasta:latest
```

Rollback path after a bad update is standard bootc (`bootc rollback` /
grub previous-entry), matching how legion handles atomic OSTree updates.

## OGC kernel pinning

The Containerfile pins a specific OGC kernel release (currently
`7.3.5-ogc3.1.fc44.x86_64`, ref `ARG OGC_VERSION`). The OGC kernel RPM
replaces the stock Fedora kernel package in the image, so rollback relies
on bootc's previous-deployment rollback rather than a second grub entry.

## Laptop tooling, services and backups (2026-12)

Phase 01 additionally installs: `git htop btop smartmontools iw mtr
wireguard-tools tcpdump borgmatic power-profiles-daemon thermald`
(ethtool already ships in the fedora-bootc base; systemd-oomd units ship in
the systemd package and are preset-enabled), and enables
`power-profiles-daemon thermald fprintd systemd-oomd` (plus the
preset file). `hasta-backup.timer` runs `borgmatic` daily against
`/etc/hasta/borgmatic/config.yaml` — a template that pushes `/var/home` and
`/etc` to the hub (dominus) over tailscale; fill in the repo path and
passphrase before first run.
