#!/usr/bin/env bash
#
# build-initramfs.sh — regenerate initramfs for the installed kernel.
# Called during image build (online phase) after kernel install.
#
set -xeuo pipefail

echo "==> Regenerating initramfs"
KERNEL=$(ls /usr/lib/modules | sort -V | tail -1)
echo "    kernel: $KERNEL"

# Bypass hooks for the offline build environment; bootc regenerates
# at install/boot time on the host, so keep this minimal and fast.
dracut --force --no-hostonly --kver "$KERNEL" \
    "/usr/lib/modules/${KERNEL}/initramfs.img"

echo "initramfs complete"
