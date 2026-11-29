#!/usr/bin/env bash
#
# hasta — central build orchestrator
# Runs build_files/ numbered scripts in order, mirroring Bazzite's
# build_files flow. Expects the repo mounted/copied at /ctx.
#
set -xeuo pipefail

echo "::group::hasta build"
cd /ctx

for script in build_files/[0-9]*.sh; do
    echo "==> running $(basename "$script")"
    bash "$script"
done

echo "::endgroup::"
