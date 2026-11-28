# hasta

Ground-up bootc OS image for Lorica — built directly on the upstream
`quay.io/fedora/fedora-bootc` base with the OGC kernel layered on top,
rather than inheriting a Bazzite/ucore base like the legion images do.

## Why

Learning project: own every step of the image-building process —
Containerfile, CI, image storage, boot/rollback plumbing — with a small
target (Lorica) instead of the whole fleet.

## Structure

- `Containerfile` — single-stage-ish bootc image: fedora-bootc 44 base,
  OGC kernel RPMs fetched at build time, minimal base tooling.
- `.github/workflows/build-image.yaml` — builds + lint-checks the image on
  every push to `main` and pushes to GHCR on success.
- `justfile` — local helpers (rebuild, lint, export a tarball for a VM).

## Boot / test flow

Rebase a test VM (or Lorica itself, later) onto the pushed image:

```
bootc switch ghcr.io/zachrielforever/hasta:latest
```

Rollback path after a bad update is standard bootc (`bootc rollback` /
grub previous-entry), matching how legion handles atomic OSTree updates.

## OGC kernel pinning

The Containerfile pins a specific OGC kernel release (currently
`7.3.5-ogc3.1.fc44.x86_64`, ref `ARG OGC_VERSION`). The stock Fedora
kernel remains installed as a fallback boot entry, so a bad OGC kernel
doesn't brick the deployment — reboot into the previous entry and rebase
back if needed.
