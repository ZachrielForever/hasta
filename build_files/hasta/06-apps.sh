#!/usr/sbin/env bash
#
# Phase 06 — hasta-specific applications.
#
# Lumo desktop app (first-party RPM, checksum-pinned), Homebrew
# runtime from the ublue brew stage, and a baked-offline flathub
# remote (definition + vendored key, no network). Flatpak app
# installs are deferred to first boot (hasta-flatpak-manager):
# buildah runners can't host extra-data sandboxes, and tying CI
# to Flathub uptime burned us once already.
set -euo pipefail

echo "==> Installing Lumo desktop app (checksum-pinned first-party RPM)..."

CONF="/ctx/lumo.conf"
# shellcheck source=/dev/null disable=SC1091
source "${CONF}"
: "${LUMO_RPM_URL:?LUMO_RPM_URL unset}"
: "${LUMO_SHA512:?LUMO_SHA512 unset}"

RPM_PATH="/tmp/lumo.rpm"
curl -fsL -o "${RPM_PATH}" "${LUMO_RPM_URL}"
echo "${LUMO_SHA512}  ${RPM_PATH}" | sha512sum --check --strict
dnf -y install "${RPM_PATH}"
rm -f "${RPM_PATH}"
rpm -q lumo

echo "==> Copying Homebrew runtime from ublue brew stage..."

if [ -d /tmp/brew-files ]; then
    cp -a /tmp/brew-files/. /
fi

echo "==> Baking flathub remote (offline: definition + key only)..."

# flatpak CLI ships in-image so the remote definition is functional
# from first boot; app *installs* still happen post-boot.
dnf -y install flatpak
# Vendored key + local files only; no network fetch here.
KEYFILE=/usr/share/hasta/flatpak/flathub.trustedkeys.gpg
flatpak --system remote-add --if-not-exists \
    --gpg-import="${KEYFILE}" \
    --title=Flathub \
    --comment="Central repository of Flatpak applications" \
    --url=https://dl.flathub.org/repo/ \
    flathub
flatpak --system remote-modify --enable flathub

echo "==> Flatpak app installs deferred to first boot (hasta-flatpak-manager)..."

dnf clean all
