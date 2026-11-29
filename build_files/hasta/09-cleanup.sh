#!/usr/sbin/env bash
#
# Phase 09 — offline cleanup (final RUN in the Containerfile).
# Skipped when invoked via build.sh (phases 01-08 only);
# the Containerfile runs it as a standalone offline RUN.
#
# Strips build-time residue with no network and no /tmp mounts,
# exactly Bazzite's cleanup.sh pattern. Runs AFTER the main
# build.sh phases.
set -euo pipefail

# Invoked from build.sh? Bail (Containerfile runs this separately).
if [ -d /tmp/system_files ] || [ -d /tmp/kernel-rpms ]; then
    echo "==> 09-cleanup: deferred to Containerfile offline RUN"
    exit 0
fi

echo "==> Cleaning package caches"
dnf clean all || true
rm -rf /var/cache/dnf /var/cache/libdnf5 /var/log/dnf.* /var/log/dnf5.log*

echo "==> Resetting machine-id style residue"
rm -f /etc/machine-id /var/lib/systemd/random-seed

echo "==> Clearing journals and tmp"
rm -rf /var/log/journal/* /tmp/* /var/tmp/*

echo "==> Docs/man trimming"
rm -rf /usr/share/doc/* || true
find /usr/share/man -type f -delete 2>/dev/null || true

echo "==> Offline cleanup complete."
