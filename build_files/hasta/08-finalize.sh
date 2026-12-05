#!/usr/sbin/env bash
#
# Phase 08 — image identity + activation (online part of finalize).
#
# Bakes image metadata for bootc/fastfetch inspection and runs
# sanity gates. Offline residue stripping happens in 07-cleanup.sh
# (final offline RUN in the Containerfile).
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

echo "==> Fetching ublue distrobox config..."
mkdir -p /etc/distrobox
curl -fsSL "https://github.com/ublue-os/toolboxes/raw/refs/heads/main/apps/docker/distrobox.ini" \
    -Lo /etc/distrobox/docker.ini

echo "==> Activating flathub remote (offline: vendored key, no network)..."

# Ordering note: the key was placed by 07-system-files; this phase
# runs after, so activation is safe. All network fetches belong to
# first boot (hasta-flatpak-manager), never here.
KEYFILE=/usr/share/hasta/flatpak/flathub.trustedkeys.gpg
if [ -f "${KEYFILE}" ]; then
    flatpak --system remote-add --if-not-exists \
        --gpg-import="${KEYFILE}" \
        --title=Flathub \
        --comment="Central repository of Flatpak applications" \
        flathub https://dl.flathub.org/repo/
    flatpak --system remote-modify --enable flathub
else
    echo "ERROR: vendored flathub key missing: ${KEYFILE}" >&2
    exit 1
fi

echo "==> Setting default hostname..."

# bootc installs leave hostname unset (boots as 'fedora'); give the
# image a sane fallback. Local overrides still win via /etc/hostname.
echo hasta > /usr/etc/hostname

echo "==> Sanity gates..."
systemctl is-enabled plasmalogin NetworkManager
test -f /usr/share/hasta/logo.ansi && echo "fastfetch logo present"
test -f /etc/skel/.config/fastfetch/config.jsonc && echo "fastfetch config present"

echo "==> Online finalize complete."
