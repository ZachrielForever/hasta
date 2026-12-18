#!/usr/sbin/env bash
#
# Phase 01 — repositories and base platform packages.
#
# Non-handheld platform stack: greenboot (boot health checks +
# auto-rollback), fwupd, fonts, sensors, system utilities.
# Deliberately excludes handheld/Steam Deck specific tooling.
set -euo pipefail

echo "==> Installing platform packages..."

dnf -y install \
    bootc \
    skopeo \
    podman \
    fprintd \
    linux-firmware \
    greenboot \
    greenboot-default-health-checks \
    fwupd \
    fwupd-plugin-modem-manager \
    google-noto-sans-cjk-fonts \
    google-noto-emoji-fonts \
    lato-fonts \
    fira-code-fonts \
    lm_sensors \
    iio-sensor-proxy \
    usbip \
    xwininfo \
    btrfs-progs \
    policycoreutils-python-utils \
    just \
    distrobox \
    snapper \
    btrfs-assistant \
    btrfsmaintenance \
    stress-ng \
    ddcutil

echo "==> Installing laptop tooling, net utilities and backup stack..."

dnf -y install \
    git \
    htop \
    btop \
    smartmontools \
    iw \
    mtr \
    wireguard-tools \
    tcpdump \
    borgmatic \
    power-profiles-daemon \
    thermald

# note: ethtool ships in the fedora-bootc base; systemd-oomd units ship in
# the systemd package and are enabled by the default preset already.

echo "==> Enabling laptop services..."

systemctl enable power-profiles-daemon thermald fprintd systemd-oomd

dnf clean all
