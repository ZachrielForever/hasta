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
