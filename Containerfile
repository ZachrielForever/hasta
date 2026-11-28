# Base: upstream Fedora bootc
FROM quay.io/fedora/fedora-bootc:44

# Base tooling: image maintenance + storage + login hardware
RUN dnf -y install bootc skopeo podman btrfs-progs fprintd linux-firmware \
    && dnf clean all

# Fetch pinned kernel RPMs in a throwaway stage, then install into the image.
# Stock Fedora kernel stays installed as the fallback boot entry.
# NOTE: ARGs must be redeclared inside each stage where they're used.
FROM scratch AS fetch
# OGC kernel (github.com/DXC-0/ogc-kernel-rpm)
ARG OGC_VERSION=7.3.5-ogc3.1.fc44.x86_64
ARG OGC_URL=https://github.com/DXC-0/ogc-kernel-rpm/releases/download/kernel-${OGC_VERSION}
ADD ${OGC_URL}/kernel-${OGC_VERSION}.rpm /rpms/
ADD ${OGC_URL}/kernel-core-${OGC_VERSION}.rpm /rpms/
ADD ${OGC_URL}/kernel-modules-${OGC_VERSION}.rpm /rpms/
ADD ${OGC_URL}/kernel-devel-${OGC_VERSION}.rpm /rpms/
ADD ${OGC_URL}/kernel-devel-matched-${OGC_VERSION}.rpm /rpms/
ADD ${OGC_URL}/kernel-headers-${OGC_VERSION}.rpm /rpms/

FROM quay.io/fedora/fedora-bootc:44
COPY --from=fetch /rpms /tmp/rpms
RUN dnf -y install /tmp/rpms/*.rpm \
    && rm -rf /tmp/rpms \
    && dnf clean all
