#!/usr/bin/env bash
#
# 01-packages — base tooling, desktop session, and quality-of-life stack
#
set -xeuo pipefail

echo "==> Installing base tooling"
dnf -y install \
    bootc \
    skopeo \
    podman \
    btrfs-progs \
    fprintd \
    linux-firmware \
    kernel-headers \
    curl

echo "==> Installing KDE Plasma session + PLM greeter"
dnf -y install \
    plasma-desktop \
    plasma-login-manager \
    konsole \
    dolphin \
    xdg-desktop-portal-kde \
    pipewire \
    pipewire-pulse \
    wireplumber \
    NetworkManager \
    plasma-nm \
    polkit

echo "==> Installing health/update subsystems"
dnf -y install \
    greenboot \
    greenboot-default-health-checks \
    fwupd

echo "==> Installing fonts"
dnf -y install \
    fira-code-fonts \
    jetbrains-mono-fonts \
    google-noto-sans-cjk-fonts \
    twitter-twemoji-fonts \
    lato-fonts

echo "==> Installing Tailscale (official repo)"
curl -fsSL https://pkgs.tailscale.com/stable/fedora/tailscale.repo \
    -o /etc/yum.repos.d/tailscale.repo
dnf -y install tailscale

dnf clean all
