#!/usr/bin/env bash
#
# cleanup.sh — strip build-time residue from the image (runs offline,
# as the final RUN in the Containerfile).
#
set -xeuo pipefail

echo "==> Cleaning package caches"
dnf clean all || true
rm -rf /var/cache/dnf /var/cache/libdnf5 /var/log/dnf.*

echo "==> Resetting machine-id style residue"
rm -f /etc/machine-id /var/lib/systemd/random-seed

echo "==> Clearing journals and tmp"
rm -rf /var/log/journal/* /tmp/* /var/tmp/*

echo "==> Restoring kernel-install hooks if shimmed"
pushd /usr/lib/kernel/install.d
for hook in 05-rpmostree.install 50-dracut.install; do
    if [ -f "$hook.bak" ]; then
        mv -f "$hook.bak" "$hook"
    fi
done
popd

echo "cleanup complete"
