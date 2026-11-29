#!/usr/sbin/env bash
#
# Phase 04 — Tailscale preconfiguration.
#
# Adds the official Tailscale repo deterministically (repo file +
# GPG key import) instead of shelling out to Tailscale's install.sh,
# whose dnf5/dnf4 plugin detection misfires on Fedora 45 images.
# tailscaled is enabled so the node joins the tailnet at first boot;
# auth happens on-device via `tailscale up`.
set -euo pipefail

echo "==> Adding Tailscale repository..."

cat > /etc/yum.repos.d/tailscale.repo <<'REPO'
[tailscale-stable]
name=Tailscale stable
baseurl=https://pkgs.tailscale.com/stable/fedora/$releasever/$basearch
enabled=1
type=rpm
repo_gpgcheck=1
gpgcheck=1
gpgkey=https://pkgs.tailscale.com/stable/fedora/repo.gpg
REPO

echo "==> Installing Tailscale..."
dnf -y install tailscale

echo "==> Enabling tailscaled..."
systemctl enable tailscaled

dnf clean all
