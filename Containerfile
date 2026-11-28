# hasta — ground-up bootc image for Lorica
# Base: upstream Fedora bootc, no Bazzite/ucore inheritance.
# Kernel: OGC kernel layered via pinned RPMs (DXC-0/ogc-kernel-rpm).

# ARGs declared here populate FROM lines only; each stage redeclares
# what it uses (podman multi-stage scoping gotcha).
ARG FEDORA_VERSION=44

# ---------------------------------------------------------------
# Stage: fetch — pull pinned OGC kernel RPMs at build time
# ---------------------------------------------------------------
FROM scratch AS fetch
ARG OGC_VERSION=7.3.5-ogc3.1.fc44.x86_64
ARG OGC_URL=https://github.com/DXC-0/ogc-kernel-rpm/releases/download/kernel-${OGC_VERSION}
ADD ${OGC_URL}/kernel-${OGC_VERSION}.rpm /rpms/
ADD ${OGC_URL}/kernel-core-${OGC_VERSION}.rpm /rpms/
ADD ${OGC_URL}/kernel-modules-${OGC_VERSION}.rpm /rpms/
ADD ${OGC_URL}/kernel-devel-${OGC_VERSION}.rpm /rpms/
ADD ${OGC_URL}/kernel-devel-matched-${OGC_VERSION}.rpm /rpms/
ADD ${OGC_URL}/kernel-headers-${OGC_VERSION}.rpm /rpms/

# ---------------------------------------------------------------
# Stage: main image
# ---------------------------------------------------------------
FROM quay.io/fedora/fedora-bootc:${FEDORA_VERSION}

# --- base tooling: image maintenance + storage + login hardware ---
RUN dnf -y install bootc skopeo podman btrfs-progs fprintd linux-firmware \
    && dnf clean all

# --- OGC kernel (replaces stock Fedora kernel) ---
COPY --from=fetch /rpms /tmp/rpms
RUN dnf -y install /tmp/rpms/*.rpm \
    && rm -rf /tmp/rpms \
    && dnf clean all

# --- desktop session: KDE Plasma (Wayland) + SDDM ---
RUN dnf -y install plasma-desktop sddm sddm-wayland-plasma \
    konsole dolphin xdg-desktop-portal-kde pipewire pipewire-pulse \
    wireplumber NetworkManager plasma-nm polkit \
    && dnf clean all

RUN systemctl enable sddm NetworkManager

# --- test plumbing (Lorica harness only) ------------------------
# LUMO_TEST_HARNESS=1 bakes in: preset user 'lorica' (password
# 'lorica', wheel, SDDM autologin), sshd with the Lumo ed25519 key
# from build_files/lumo-test-key.pub. Default OFF for releases.
ARG LUMO_TEST_HARNESS=0

COPY build_files/lumo-test-key.pub /tmp/lumo-test-key.pub
RUN if [ "$LUMO_TEST_HARNESS" = "1" ]; then \
      useradd -m -G wheel -s /bin/bash lorica \
      && echo 'lorica:lorica' | chpasswd \
      && install -D -m 600 /tmp/lumo-test-key.pub /home/lorica/.ssh/authorized_keys \
      && chown -R lorica:lorica /home/lorica/.ssh \
      && dnf -y install openssh-server \
      && mkdir -p /etc/ssh \
      && echo 'PasswordAuthentication yes' > /etc/ssh/sshd_config.d/50-lorica-test.conf \
      && echo 'PubkeyAuthentication yes' >> /etc/ssh/sshd_config.d/50-lorica-test.conf \
      && systemctl enable sshd \
      && mkdir -p /etc/sddm.conf.d \
      && printf '[Autologin]\nUser=lorica\nSession=plasma.desktop\n' > /etc/sddm.conf.d/99-test-autologin.conf; \
    fi \
    && rm -f /tmp/lumo-test-key.pub
