#!/usr/bin/env bash
#
# 04-test-harness — Lorica VM interrogation plumbing, gated OFF by default.
# LUMO_TEST_HARNESS=1 bakes in: preset user 'lorica' (password 'lorica',
# wheel), sshd with the Lumo ed25519 key, PLM autologin.
#
set -xeuo pipefail

if [ "${LUMO_TEST_HARNESS:-0}" != "1" ]; then
    echo "==> Test harness disabled, skipping"
    exit 0
fi

echo "==> Baking test harness"
useradd -m -G wheel -s /bin/bash lorica
echo 'lorica:lorica' | chpasswd

dnf -y install openssh-server

install -D -m 600 /ctx/build_files/lumo-test-key.pub \
    /home/lorica/.ssh/authorized_keys
chown -R lorica:lorica /home/lorica/.ssh

mkdir -p /etc/ssh /etc/plasmalogin.conf.d
echo 'PasswordAuthentication yes' > /etc/ssh/sshd_config.d/50-lorica-test.conf
echo 'PubkeyAuthentication yes' >> /etc/ssh/sshd_config.d/50-lorica-test.conf
systemctl enable sshd

printf "[Autologin]\nUser=lorica\nSession=plasma.desktop\n" \
    > /etc/plasmalogin.conf.d/99-test-autologin.conf

dnf clean all
