#!/usr/sbin/env bash
#
# Phase 04 — Tailscale preconfiguration.
#
# Installs the Tailscale repo and client; enables tailscaled.
# Login/auth happens at first boot via `tailscale up`.
set -euo pipefail

echo "==> Installing Tailscale..."

curl -fsSL https://tailscale.com/install.sh | sh

systemctl enable tailscaled
