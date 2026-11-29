#!/usr/sbin/env bash
#
# Phase 04 — Tailscale preconfiguration.
#
# Installs the Tailscale client and enables tailscaled so the
# node joins the tailnet at first boot; auth happens on-device
# via `tailscale up`.
set -euo pipefail

echo "==> Installing Tailscale..."

curl -fsSL https://tailscale.com/install.sh | sh

echo "==> Enabling tailscaled..."
systemctl enable tailscaled
