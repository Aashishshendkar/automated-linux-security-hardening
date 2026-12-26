#!/usr/bin/env bash
# Opt-in SSH hardening. Use only from a local VM console after confirming key access.
set -euo pipefail

if [[ $EUID -ne 0 ]]; then
  echo "Run with: sudo $0"
  exit 1
fi

if ! command -v sshd >/dev/null 2>&1 || [[ ! -f /etc/ssh/sshd_config ]]; then
  echo "OpenSSH server is not installed. Install openssh-server first."
  exit 1
fi

echo "WARNING: This changes SSH authentication and may lock you out."
echo "Use only from the VM console. Confirm a non-root sudo user and working SSH key."
read -r -p "Have you tested SSH key login for a non-root user? Type YES: " answer
[[ "$answer" == "YES" ]] || { echo "Cancelled."; exit 0; }

BACKUP="/etc/ssh/sshd_config.backup.$(date +%Y%m%d-%H%M%S)"
cp -a /etc/ssh/sshd_config "$BACKUP"
echo "Backup created: $BACKUP"

# Apply explicit settings. Existing Include directives may override settings on some systems;
# validate the effective configuration before restarting.
if grep -qE '^[#[:space:]]*PermitRootLogin' /etc/ssh/sshd_config; then
  sed -i -E 's/^[#[:space:]]*PermitRootLogin.*/PermitRootLogin no/' /etc/ssh/sshd_config
else
  echo 'PermitRootLogin no' >> /etc/ssh/sshd_config
fi

if grep -qE '^[#[:space:]]*PubkeyAuthentication' /etc/ssh/sshd_config; then
  sed -i -E 's/^[#[:space:]]*PubkeyAuthentication.*/PubkeyAuthentication yes/' /etc/ssh/sshd_config
else
  echo 'PubkeyAuthentication yes' >> /etc/ssh/sshd_config
fi

if grep -qE '^[#[:space:]]*PasswordAuthentication' /etc/ssh/sshd_config; then
  sed -i -E 's/^[#[:space:]]*PasswordAuthentication.*/PasswordAuthentication no/' /etc/ssh/sshd_config
else
  echo 'PasswordAuthentication no' >> /etc/ssh/sshd_config
fi

if sshd -t; then
  echo "SSH configuration syntax is valid."
  read -r -p "Restart SSH service now? Type YES: " restart_answer
  if [[ "$restart_answer" == "YES" ]]; then
    if systemctl restart ssh; then
      echo "SSH service restarted."
    else
      systemctl restart sshd
      echo "sshd service restarted."
    fi
  else
    echo "Not restarted. Review config and restart manually when ready."
  fi
else
  echo "Invalid SSH configuration. Restoring backup."
  cp -a "$BACKUP" /etc/ssh/sshd_config
  exit 1
fi
