# hasta — ground-up bootc image for Lorica
# Base: upstream Fedora bootc (current stable), no Bazzite/ucore inheritance.
# Kernel: OGC kernel via uBlue's akmods OCI feed (same route Bazzite uses).

# ARGs declared here populate FROM lines only; each stage redeclares
# what it uses (podman multi-stage scoping gotcha).
ARG FEDORA_VERSION=45

# ---------------------------------------------------------------
# Stage: akmods — OGC kernel RPMs (FROM scratch image, RPM payload)
# Pin = akmods tag: ogc-<fedora>-<kernel-version>
# ---------------------------------------------------------------
ARG AKMODS_TAG=ogc-45-7.3.5-ogc3.1.fc45.x86_64
FROM ghcr.io/ublue-os/akmods:${AKMODS_TAG} AS akmods

# ---------------------------------------------------------------
# Stage: main image
# ---------------------------------------------------------------
FROM quay.io/fedora/fedora-bootc:${FEDORA_VERSION}

# --- base tooling: image maintenance + storage + login hardware ---
RUN dnf -y install bootc skopeo podman btrfs-progs fprintd linux-firmware \
    kernel-headers \
    && dnf clean all

# --- OGC kernel (replaces stock Fedora kernel) ---
COPY --from=akmods /kernel-rpms /tmp/kernel-rpms
RUN dnf -y install /tmp/kernel-rpms/*.rpm \
    && rm -rf /tmp/kernel-rpms \
    && dnf clean all

# --- desktop session: KDE Plasma (Wayland) + PLM greeter ---
RUN dnf -y install plasma-desktop plasma-login-manager \
    konsole dolphin xdg-desktop-portal-kde pipewire pipewire-pulse \
    wireplumber NetworkManager plasma-nm polkit \
    && dnf clean all

RUN systemctl enable plasmalogin NetworkManager

# --- test plumbing (Lorica harness only) ------------------------
# LUMO_TEST_HARNESS=1 bakes in: preset user 'lorica' (password
# 'lorica', wheel, PLM autologin), sshd with the Lumo ed25519 key
# from build_files/lumo-test-key.pub. Default OFF for releases.
ARG LUMO_TEST_HARNESS=0

COPY build_files/lumo-test-key.pub /tmp/lumo-test-key.pub
RUN if [ "$LUMO_TEST_HARNESS" = "1" ]; then \
      useradd -m -G wheel -s /bin/bash lorica \
      && echo 'lorica:lorica' | chpasswd \
      && install -D -m 600 /tmp/lumo-test-key.pub /home/lorica/.ssh/authorized_keys \
      && chown -R lorica:lorica /home/lorica/.ssh \
      && dnf -y install openssh-server \
      && mkdir -p /etc/ssh /etc/plasmalogin.conf.d \
      && echo 'PasswordAuthentication yes' > /etc/ssh/sshd_config.d/50-lorica-test.conf \
      && echo 'PubkeyAuthentication yes' >> /etc/ssh/sshd_config.d/50-lorica-test.conf \
      && systemctl enable sshd \
      && printf "[Autologin]\nUser=lorica\nSession=plasma.desktop\n" > /etc/plasmalogin.conf.d/99-test-autologin.conf; \
    fi \
    && rm -f /tmp/lumo-test-key.pub
