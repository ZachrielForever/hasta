#!/usr/bin/env bash
#
# 02-kernel — replace the stock Fedora kernel with the OGC kernel.
# Uses Bazzite-style shims to bypass kernel-install hooks (dracut +
# rpm-ostree triggers) during image build; initramfs is regenerated
# manually in build-initramfs.sh.
#
set -xeuo pipefail

echo "==> Shimming kernel-install hooks"
pushd /usr/lib/kernel/install.d
for hook in 05-rpmostree.install 50-dracut.install; do
    if [ -f "$hook" ]; then
        mv -f "$hook" "$hook.bak"
    fi
    printf '%s\n' '#!/bin/sh' 'exit 0' > "$hook"
    chmod +x "$hook"
done
popd

echo "==> Removing stock Fedora kernel"
dnf -y remove \
    kernel \
    kernel-core \
    kernel-modules \
    kernel-modules-core \
    kernel-devel \
    kernel-devel-matched || true

echo "==> Installing OGC kernel (uBlue akmods feed)"
dnf -y install /tmp/kernel-rpms/*.rpm
rm -rf /tmp/kernel-rpms

dnf clean all
