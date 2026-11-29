#!/usr/sbin/env bash
#
# Phase 02 — OGC kernel installation.
#
# Shim dracut/rpm-ostree kernel-install triggers (they can't run
# correctly inside a container build), wipe any stock kernel
# packages, then install the OGC kernel RPMs cleanly. Exactly one
# kernel: the OGC one.
set -euo pipefail

echo "==> Shimming kernel-install triggers..."

pushd /usr/lib/kernel/install.d
    for f in 05-rpmostree.install 50-dracut.install; do
        if [ -f "$f" ]; then
            mv -f "$f" "$f.bak"
            printf '%s\n' '#!/bin/sh' 'exit 0' > "$f"
            chmod +x "$f"
        fi
    done
popd

echo "==> Removing stock kernel packages..."

declare -a KERNEL_PACKAGES=(
    "kernel"
    "kernel-core"
    "kernel-modules"
    "kernel-modules-core"
    "kernel-modules-extra"
    "kernel-devel"
    "kernel-devel-matched"
    "kernel-headers"
    "kernel-tools"
    "kernel-tools-libs"
)

for pkg in "${KERNEL_PACKAGES[@]}"; do
    rpm -q --quiet "$pkg" && dnf -y remove "$pkg" || true
done

echo "==> Installing OGC kernel..."

dnf -y install /tmp/kernel-rpms/*.rpm

echo "==> Restoring kernel-install triggers..."

pushd /usr/lib/kernel/install.d
    for f in 05-rpmostree.install 50-dracut.install; do
        if [ -f "$f.bak" ]; then
            mv -f "$f.bak" "$f"
        fi
    done
popd

# Record the running kernel version into image metadata for
# later phases and sanity checks.
rpm -q --qf '%{VERSION}-%{RELEASE}.%{ARCH}\n' kernel-core > /usr/share/hasta-kernel-version 2>/dev/null || true

dnf clean all
