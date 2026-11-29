# hasta — ground-up bootc image for Lorica
# Base: upstream Fedora bootc (current stable), no Bazzite/ucore inheritance.
# Kernel: OGC kernel via uBlue's akmods OCI feed (same route Bazzite uses).
# Structure: numbered build phases in build_files/hasta/, orchestrated
# by build_files/build.sh (Bazzite-style), with a final offline cleanup.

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
# Stage: ctx — build context (scripts, system_files, test key)
# ---------------------------------------------------------------
FROM scratch AS ctx
COPY build_files/ /ctx/
COPY system_files/ /system_files/
COPY build_files/lumo-test-key.pub /tmp/lumo-test-key.pub

# ---------------------------------------------------------------
# Stage: main image
# ---------------------------------------------------------------
FROM quay.io/fedora/fedora-bootc:${FEDORA_VERSION}

# Minimal bootstrap tooling required before phases run.
# (dnf curl is already in base; explicit here for clarity.)
RUN dnf -y install curl && dnf clean all

# --- run all build phases (online) ------------------------------
ARG FEDORA_VERSION
ARG LUMO_TEST_HARNESS=0

RUN --mount=type=bind,from=ctx,source=/,target=/ctx,readonly \
    --mount=type=bind,from=akmods,src=/kernel-rpms,dst=/tmp/kernel-rpms,readonly \
    --mount=type=bind,from=ctx,source=/system_files,target=/tmp/system_files,readonly \
    --mount=type=bind,from=ctx,source=/tmp/lumo-test-key.pub,target=/tmp/lumo-test-key.pub,readonly \
    /ctx/build.sh

# --- offline cleanup (final phase, mirrors Bazzite's cleanup.sh) ---
RUN --mount=type=bind,from=ctx,source=/,target=/ctx,readonly \
    bash /ctx/hasta/07-cleanup.sh

# bootc sanity gate, per legion doctrine: green gates docs/features.
RUN bootc container lint
