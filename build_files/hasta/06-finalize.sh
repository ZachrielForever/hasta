#!/usr/sbin/env bash
#
# Phase 06 — image identity and finalize.
#
# Bake image metadata (labels/environ), sanity-check the
# deployment config, clean up junk from the build.
set -euo pipefail

echo "==> Writing image metadata..."

mkdir -p /usr/share/hasta
cat > /usr/share/hasta/image-info <<EOF
IMAGE_NAME=hasta
IMAGE_VENDOR=zachrielforever
FEDORA_VERSION=${FEDORA_VERSION:-unknown}
KERNEL_VERSION=$(rpm -q --qf '%{VERSION}-%{RELEASE}.%{ARCH}' kernel-core 2>/dev/null || echo unknown)
BUILD_DATE=$(date -u +%Y-%m-%dT%H:%M:%SZ)
EOF

echo "==> Sanity: enabled display-manager..."
systemctl get-default || true
systemctl is-enabled plasmalogin NetworkManager

echo "==> Cleanup..."

# dnf leftovers, docs and caches
dnf clean all
rm -rf /var/cache/dnf /var/cache/private /var/lib/dnf

# docs/locales trimming (keep en + common)
rm -rf /usr/share/doc/* || true
find /usr/share/man -type f -delete 2>/dev/null || true

echo "==> Hasta finalize complete."
