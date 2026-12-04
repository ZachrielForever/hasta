#!/usr/sbin/env bash
#
# Phase 02b — Bake OGC kernel initramfs at build time.
#
# OGC kernel RPMs ship no initramfs. Without one, bootc installs fall
# back to an init=/ostree-prepare-root karg that panics at boot.
# Generate a generic initramfs so /usr/lib/modules/$KVER/initramfs.img
# exists, matching green-node layout (Helius reference).
set -euo pipefail

KVER="$(cat /usr/share/hasta-kernel-version)"
KMOD_DIR="/usr/lib/modules/${KVER}"
OUT="${KMOD_DIR}/initramfs.img"

test -f "${KMOD_DIR}/vmlinuz" || { echo "ERROR: no vmlinuz for ${KVER}" >&2; exit 1; }

# /root is a dangling symlink in the build container; dracut-install
# chokes on it. Shadow with a real dir while dracut runs.
had_symlink=0
if [ -L /root ]; then
    had_symlink=1
    mv -f /root /root.dracut.bak
fi
mkdir -p /root
restore_root() {
    rm -rf /root
    if [ "$had_symlink" -eq 1 ]; then
        mv -f /root.dracut.bak /root
    fi
}
trap restore_root EXIT

echo "==> Ensuring ostree dracut module is requested..."
# Some bootc base configs omit it from the default module set;
# without it the initramfs can't mount the ostree deployment.
mkdir -p /etc/dracut.conf.d
printf 'add_dracutmodules+=" ostree "\n' > /etc/dracut.conf.d/50-hasta-ostree.conf

echo "==> Generating initramfs for ${KVER} (no-hostonly)..."
dracut --no-hostonly --force "${OUT}" "${KVER}"

echo "==> Verifying initramfs contents..."
lsinitrd "${OUT}" > /tmp/lsinitrd.out
for probe in \
    "usr/lib/ostree/ostree-prepare-root" \
    "kernel/fs/erofs/erofs.ko" \
    "kernel/fs/overlayfs/overlay.ko"; do
    if ! grep -q "${probe}" /tmp/lsinitrd.out; then
        echo "ERROR: initramfs missing ${probe}" >&2
        exit 1
    fi
done
rm -f /tmp/lsinitrd.out

echo "==> Initramfs baked: ${OUT} ($(du -h "${OUT}" | cut -f1))"
