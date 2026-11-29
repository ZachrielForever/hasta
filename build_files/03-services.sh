#!/usr/bin/env bash
#
# 03-services — systemd enablement for the desktop session
#
set -xeuo pipefail

echo "==> Enabling core services"
systemctl enable plasmalogin.service
systemctl enable NetworkManager.service
systemctl enable fwupd.service
systemctl enable tailscaled.service
