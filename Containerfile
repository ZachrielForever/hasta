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
# Stage: brew — Homebrew runtime for the ublue tap (VScodium etc.)
# ---------------------------------------------------------------
FROM ghcr.io/ublue-os/brew:latest AS brew

# ---------------------------------------------------------------
# Stage: ctx — build context (scripts, system_files, pins, key)
# ---------------------------------------------------------------
FROM scratch AS ctx
COPY build_files/ /ctx/
COPY system_files/ /system_files/

# ---------------------------------------------------------------
# Stage: main image
# ---------------------------------------------------------------
FROM quay.io/fedora/fedora-bootc:${FEDORA_VERSION}

# --- unpack build context into the image root ------------------
# COPY --from (not RUN --mount=type=bind,from=) — the bind form
# fails on some runner buildah versions against scratch stages.
# These paths are removed again in 09-cleanup.
COPY --from=ctx /ctx/ /ctx/
COPY --from=ctx /system_files/ /tmp/system_files/
COPY --from=akmods /kernel-rpms/ /tmp/kernel-rpms/
COPY --from=brew /system_files/ /tmp/brew-files/
COPY build_files/lumo-test-key.pub /tmp/lumo-test-key.pub

# --- run all build phases (online) ------------------------------
ARG FEDORA_VERSION
ARG LUMO_TEST_HARNESS=0

RUN /ctx/build.sh

# --- offline cleanup (final phase, mirrors Bazzite's cleanup.sh) ---
RUN bash /ctx/hasta/09-cleanup.sh \
    && rm -rf /ctx /tmp/kernel-rpms /tmp/system_files /tmp/brew-files /tmp/lumo-test-key.pub

# bootc sanity gate, per legion doctrine: green gates docs/features.
RUN bootc container lint
