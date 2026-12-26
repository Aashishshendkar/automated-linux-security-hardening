#!/usr/bin/env bash
# Configure UFW with a conservative baseline. Run from the VM console.
set -euo pipefail

if [[ $EUID -ne 0 ]]; then
  echo "Run with: sudo $0"
  exit 1
fi

if ! command -v apt-get >/dev/null 2>&1; then
  echo "This script currently supports Ubuntu/Debian systems using apt."
  exit 1
fi

echo "This will install UFW, allow OpenSSH, and enable the firewall."
echo "If you are connected remotely, confirm the SSH port before continuing."
read -r -p "Continue? Type YES: " answer
[[ "$answer" == "YES" ]] || { echo "Cancelled."; exit 0; }

apt-get update
DEBIAN_FRONTEND=noninteractive apt-get install -y ufw

# Ensure SSH is allowed before enabling UFW to reduce lockout risk.
ufw allow OpenSSH
ufw default deny incoming
ufw default allow outgoing
ufw --force enable
ufw status verbose
