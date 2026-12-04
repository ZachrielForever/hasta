#!/usr/sbin/env bash
#
# Phase 04b — Ollama connection-node stub.
#
# Ships the ollama CLI/client binary only, plus a (disabled) systemd
# service for later use. Hasta is a connection node: models live on
# Helius; this node talks to them over the tailnet. The service is
# intentionally NOT enabled — flipping it on is a local decision.
set -euo pipefail

OLLAMA_VERSION="v0.40.21"
OLLAMA_SHA256="cd138f8e33433ad7d5c227859e7dc04f6333e69fb1ad1729da5d972602064d7b"
TARBALL="ollama-linux-amd64.tar.zst"
URL="https://github.com/ollama/ollama/releases/download/${OLLAMA_VERSION}/${TARBALL}"

dnf -y install zstd

echo "==> Fetching ollama ${OLLAMA_VERSION}..."
curl -fsSL -o "/tmp/${TARBALL}" "${URL}"

echo "==> Verifying checksum..."
echo "${OLLAMA_SHA256}  /tmp/${TARBALL}" | sha256sum --check --strict

echo "==> Extracting CLI binary only (connection-node role)..."
tar --use-compress-program=unzstd -xf "/tmp/${TARBALL}" -C /tmp bin/ollama
install -m 0755 /tmp/bin/ollama /usr/bin/ollama
rm -rf "/tmp/${TARBALL}" /tmp/bin

/usr/bin/ollama --version

echo "==> Shipping systemd service (disabled by default)..."
cat > /usr/lib/systemd/system/ollama.service <<'EOF'
[Unit]
Description=Ollama LLM service (connection node role)
Documentation=https://github.com/ollama/ollama
After=network-online.target

[Service]
ExecStart=/usr/bin/ollama serve
User=ollama
Group=ollama
Restart=on-failure
# Models stay off this node; keep storage bounded if ever enabled.
Environment=OLLAMA_MODELS=/var/lib/ollama

[Install]
WantedBy=multi-user.target
EOF

echo "==> Creating system user..."
getent group ollama >/dev/null || groupadd -r ollama
getent passwd ollama >/dev/null || useradd -r -g ollama -d /var/lib/ollama -s /usr/sbin/nologin ollama

echo "==> Ollama stub complete (service NOT enabled)."
