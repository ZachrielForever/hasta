#!/usr/sbin/env bash
#
# Phase 03 — KDE Plasma desktop session.
#
# Plasma (Wayland) + PLM greeter, core applications, portal
# stack, PipeWire audio, networking, and the xdg essentials.
set -euo pipefail

echo "==> Installing desktop session..."

dnf -y install \
    plasma-desktop \
    plasma-login-manager \
    plasma-nm \
    plasma-pa \
    plasma-workspace \
    konsole \
    dolphin \
    xdg-desktop-portal-kde \
    xdg-user-dirs \
    pipewire \
    pipewire-pulse \
    wireplumber \
    NetworkManager \
    polkit \
    fastfetch \
    fish

# Enable the session-critical services.
systemctl enable plasmalogin NetworkManager

dnf clean all
