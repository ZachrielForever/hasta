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
# flathub.org/dl.flathub.org .flatpakrepo/.key endpoints redirect-loop
# as of Dec 2026; bake the remote definition + key directly instead.
# Key is Flathub's published signing key (fingerprint 6E5C...7CAE),
# vendored from a working green-node install.
KEYFILE=/usr/share/hasta/flatpak/flathub.trustedkeys.gpg
flatpak --system remote-add --if-not-exists \
    --gpg-import="${KEYFILE}" \
    --title=Flathub \
    --comment="Central repository of Flatpak applications" \
    --url=https://dl.flathub.org/repo/ \
    flathub
flatpak --system remote-modify --enable flathub
# The repo summary itself serves fine; fail loudly if it doesn't.
flatpak --system remote-ls flathub > /dev/null

echo "==> Installing flatpaks (build-time, system-wide)..."
mkdir -p /root/.cache 2>/dev/null || true  # mute flatpak dconf CRITICALs (overlayfs /root quirk)

# Note: Spotify (com.spotify.Client) is NOT here — its Flathub package
# uses extra-data (proprietary payload fetched inside the sandbox at
# install time), which needs user namespaces and fails in buildah.
# It installs at first boot via hasta-flatpak-manager.service, the
# same pattern Bazzite uses for first-boot flatpaks.
FLATPAKS=(
    com.github.IsmaelMartinez.teams_for_linux
    dev.vencord.Vesktop
    com.github.tchx84.Flatseal
    one.ablaze.floorp
    io.mgba.mGBA
)

for app in "${FLATPAKS[@]}"; do
    flatpak install --system --noninteractive --or-update "$app" \
        || echo "WARN: flatpak install failed: $app (check flathub app-id)"
done

# Gate: all six must be present; a missing one is still a build failure.
for app in "${FLATPAKS[@]}"; do
    flatpak list --system --app | grep -q "$app" \
        || { echo "ERROR: flatpak missing after install attempt: $app"; exit 1; }
done

# VScodium rides the first-boot manager alongside Spotify:
# brew wants a writable HOME and real runtime env at install time,
# so it cannot run inside buildah (same class as extra-data flatpaks).
echo "==> VScodium deferred to first-boot (hasta-flatpak-manager handles it)"

dnf clean all
