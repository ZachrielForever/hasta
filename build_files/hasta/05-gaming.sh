#!/usr/sbin/env bash
#
# Phase 05 — gaming stack (Bazzite-faithful, deck-trimmed).
#
# Full stack: Terra repo (gamescope/umu/ntsync), Steam, controllers,
# VA-API/mesa for the AMD iGPU, mGBA for GB/GBC/GBA. eGPU future-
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
    mgba-qt

echo "==> Installing mesa VA-API/Vulkan stack (AMD iGPU + eGPU-ready)..."

dnf -y install \
    mesa-va-drivers \
    mesa-vdpau-drivers \
    mesa-vulkan-drivers \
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
