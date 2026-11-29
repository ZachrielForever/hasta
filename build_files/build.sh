#!/usr/sbin/env bash
#
# Hasta image build: orchestrator.
# Runs numbered phase scripts from build_files/hasta/ in order,
# with halt-on-error (set -e inherited from the RUN environment).
#
# Called from the Containerfile with /ctx bound to build_files/.
set -euo pipefail

PHASE_DIR="/ctx/hasta"

for phase in "${PHASE_DIR}"/[0-9]*.sh; do
    echo "::group::Phase: $(basename "${phase}")"
    bash "${phase}"
    echo "::endgroup::"
done

echo "Hasta image build complete."
