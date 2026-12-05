#!/usr/sbin/env bash
#
# Phase 05 — hasta system_files overlay.
#
# Copies repo system_files/ tree into the image root: skel config
# (fastfetch ASCII logo, fish), branding, and the test-harness
# plumbing when LUMO_TEST_HARNESS=1.
set -euo pipefail

echo "==> Applying system_files overlay..."

if [ -d /tmp/system_files/hasta ]; then
    cp -a /tmp/system_files/hasta/. /
fi

# --- test harness (lorica user, sshd, autologin) ---
if [ "${LUMO_TEST_HARNESS:-0}" = "1" ]; then
    echo "==> Test harness: baking in user + sshd + autologin..."

    useradd -m -G wheel -s /usr/bin/fish lorica
    echo 'lorica:lorica' | chpasswd
    install -D -m 600 /tmp/lumo-test-key.pub /home/lorica/.ssh/authorized_keys
    chown -R lorica:lorica /home/lorica/.ssh

    dnf -y install openssh-server

    mkdir -p /etc/ssh /etc/plasmalogin.conf.d
    echo 'PasswordAuthentication yes' > /etc/ssh/sshd_config.d/50-lorica-test.conf
    echo 'PubkeyAuthentication yes' >> /etc/ssh/sshd_config.d/50-lorica-test.conf
    systemctl enable sshd

    printf '[Autologin]\nUser=lorica\nSession=plasma.desktop\n' > /etc/plasmalogin.conf.d/99-test-autologin.conf
fi
