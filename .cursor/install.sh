#!/usr/bin/env bash
# Idempotent Cloud Agent install for template-lab.
# Installs PowerShell (pwsh), which the template validation / CI uses.
set -euo pipefail

PWSH_VERSION="7.6.6"
INSTALL_DIR="/opt/microsoft/powershell/7"

if command -v pwsh >/dev/null 2>&1; then
  echo "pwsh already installed: $(pwsh --version)"
  exit 0
fi

echo "Installing PowerShell ${PWSH_VERSION}..."

# Runtime dependencies for PowerShell on Ubuntu.
sudo apt-get update
sudo apt-get install -y --no-install-recommends \
  ca-certificates \
  curl \
  libicu74 \
  libssl3 \
  less \
  locales

tarball="/tmp/powershell-${PWSH_VERSION}-linux-x64.tar.gz"
url="https://github.com/PowerShell/PowerShell/releases/download/v${PWSH_VERSION}/powershell-${PWSH_VERSION}-linux-x64.tar.gz"

curl -fSL "${url}" -o "${tarball}"

sudo mkdir -p "${INSTALL_DIR}"
sudo tar zxf "${tarball}" -C "${INSTALL_DIR}"
sudo chmod +x "${INSTALL_DIR}/pwsh"
sudo ln -sf "${INSTALL_DIR}/pwsh" /usr/bin/pwsh

rm -f "${tarball}"

echo "PowerShell installed: $(pwsh --version)"
