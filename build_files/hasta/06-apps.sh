#!/usr/sbin/env bash
#
# Phase 06 — hasta-specific applications.
#
# Lumo desktop app (first-party RPM, checksum-pinned), flatpaks
# (Teams, Spotify, Vesktop, Flatseal, Floorp) on a baked flathub
# remote, Homebrew runtime from the ublue brew stage, VScodium.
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

echo "==> Baking flathub remote..."

dnf -y install flatpak
flatpak --system remote-add --if-not-exists flathub \
    https://flathub.org/repo/flathub.flatpakrepo

echo "==> Installing flatpaks (build-time, system-wide)..."

flatpak install --system --noninteractive --or-update \
    com.github.IsmaelMartinez.teams_for_linux \
    com.spotify.Client \
    dev.vencord.Vesktop \
    com.github.tchx84.Flatseal \
    one.floorp.Floorp \
    io.mgba.mGBA

echo "==> VScodium via brew (best-effort at build; brew usable at boot)..."

if command -v brew >/dev/null 2>&1; then
    brew install --cask vscodium || echo "WARN: vscodium brew install failed; install at first boot with: brew install --cask vscodium"
else
    echo "WARN: brew not on PATH at build; install vscodium at first boot with: brew install --cask vscodium"
fi

dnf clean all
