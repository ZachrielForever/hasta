#!/usr/sbin/env bash
#
# Phase 05 — gaming stack (Bazzite-faithful, deck-trimmed).
#
# Full stack: Terra repo (gamescope/umu/ntsync), Steam, controllers,
# 32-bit Vulkan + VA-API tooling for AMD iGPU (eGPU-ready).
# proofing included; Steam-Deck-only bits (jupiter sd-mount, deck
# session files) deliberately excluded — desktop profile.
set -euo pipefail

echo "==> Adding Terra repository..."

dnf -y install \
    --nogpgcheck \
    --setopt=terra.skip_if_unavailable=False \
    --repofrompath 'terra,https://repos.fyralabs.com/terra$releasever' \
    terra-release terra-release-extras terra-release-mesa

echo "==> Installing gaming stack..."

dnf -y install \
    terra-gamescope.x86_64 \
    terra-gamescope-libs.x86_64 \
    terra-gamescope-libs.i686 \
    umu-launcher \
    umu-wrapper \
    ntsync-autoload \
    udev-joystick-blacklist-rm \
    dmemcg-booster \
    plasma-foreground-booster-dmemcg \
    steam \
    steam-devices \
    dbus-x11 \
    xrandr \
    evtest \
    hidapi \

echo "==> Ensuring 32-bit Vulkan + VA-API tooling (AMD iGPU + eGPU-ready)..."

# fc45 folds VA-API/VDPAU drivers into mesa-dri-drivers (shipped in
# the base image); the gaming gap is the 32-bit counterparts for
# Wine/Proton. libva-utils for vaapi diagnostics at runtime.
dnf -y install \
    mesa-dri-drivers.i686 \
    mesa-vulkan-drivers.i686 \
    libva-utils

echo "==> Suppressing deck-only foreground-booster desktop entry..."
if [ -f /usr/share/applications/org.kde.foreground-booster.desktop ]; then
    desktop-file-edit \
        --set-key=NoDisplay --set-value=true \
        --set-key=Hidden --set-value=true \
        /usr/share/applications/org.kde.foreground-booster.desktop
fi

dnf clean all
