#!/usr/bin/env bash
#
# 05-system-files — apply the system_files overlay tree into the image.
# Files here are hasta-owned config layered over packaged defaults.
#
set -xeuo pipefail

echo "==> Applying system_files overlay"
cp -r /ctx/system_files/* /

# Ensure scripts we ship are executable
find /usr/share/hasta -name '*.sh' -exec chmod +x {} \; 2>/dev/null || true
