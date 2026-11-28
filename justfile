default:
  @just --list

# Build the image locally with podman (matches what CI does)
build:
  podman build -t hasta:local .

# Lint the local image via bootc
lint:
  podman run --rm hasta:local bootc container lint

# Export the local image to a tarball for VM boot testing
export out="/var/tmp/hasta.tar":
  #!/bin/bash
  set -euo pipefail
  podman save -o "{{out}}" localhost/hasta:local
  echo "wrote {{out}}"

# Assert the built image has the session stack (no boot needed)
# Pass LUMO_TEST_HARNESS=1 at build time for test plumbing
check has_session:
  #!/bin/bash
  set -euo pipefail
  for pkg in plasma-desktop sddm sddm-wayland-plasma konsole dolphin pipewire NetworkManager; do
    if ! podman run --rm hasta:local rpm -q "$pkg" > /dev/null; then
      echo "MISSING: $pkg" >&2; exit 1
    fi
  done
  echo "session stack present: OK"

# Local build with test harness enabled
build-test:
  podman build --build-arg LUMO_TEST_HARNESS=1 -t hasta:local .
