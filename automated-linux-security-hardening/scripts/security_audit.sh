#!/usr/bin/env bash
# Read-only baseline security audit for Ubuntu/Debian Linux.
set -u

if [[ $EUID -eq 0 ]]; then
  SUDO=""
elif command -v sudo >/dev/null 2>&1; then
  SUDO="sudo"
else
  SUDO=""
fi

OUT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/reports"
mkdir -p "$OUT_DIR"
REPORT="$OUT_DIR/security-audit-$(date +%Y%m%d-%H%M%S).txt"

section() { printf '\n===== %s =====\n' "$1" | tee -a "$REPORT"; }
run_check() {
  local title="$1"; shift
  section "$title"
  "$@" 2>&1 | tee -a "$REPORT" || true
}

{
  echo "Linux Security Audit"
  echo "Date: $(date -Is)"
  echo "Host: $(hostname)"
  echo "OS: $(. /etc/os-release 2>/dev/null; echo "${PRETTY_NAME:-Unknown}")"
  echo "Kernel: $(uname -r)"
} | tee "$REPORT"

section "Current user and privileges"
id | tee -a "$REPORT"
if [[ -n "${SUDO:-}" ]]; then
  echo "sudo available" | tee -a "$REPORT"
else
  echo "sudo not detected or running as root" | tee -a "$REPORT"
fi

section "Pending package updates (read-only)"
if command -v apt >/dev/null 2>&1; then
  apt list --upgradable 2>/dev/null | head -n 30 | tee -a "$REPORT"
else
  echo "apt not available" | tee -a "$REPORT"
fi

section "Firewall status"
if command -v ufw >/dev/null 2>&1; then
  ufw status verbose 2>&1 | tee -a "$REPORT" || true
else
  echo "UFW is not installed" | tee -a "$REPORT"
fi

section "Fail2ban status"
if command -v fail2ban-client >/dev/null 2>&1; then
  fail2ban-client status 2>&1 | tee -a "$REPORT" || true
else
  echo "Fail2ban is not installed" | tee -a "$REPORT"
fi

section "SSH effective configuration (selected settings)"
if command -v sshd >/dev/null 2>&1; then
  sshd -T 2>/dev/null | grep -E '^(permitrootlogin|passwordauthentication|pubkeyauthentication)' | tee -a "$REPORT" || true
elif [[ -f /etc/ssh/sshd_config ]]; then
  grep -Ei '^[[:space:]]*(PermitRootLogin|PasswordAuthentication|PubkeyAuthentication)' /etc/ssh/sshd_config | tee -a "$REPORT" || true
else
  echo "OpenSSH server configuration not found" | tee -a "$REPORT"
fi

section "Listening network sockets"
if command -v ss >/dev/null 2>&1; then
  ss -tulpen 2>&1 | tee -a "$REPORT" || true
else
  echo "ss command not available" | tee -a "$REPORT"
fi

section "World-writable files (common local paths; may take a moment)"
find /etc /var/www -xdev -type f -perm -0002 -print 2>/dev/null | head -n 100 | tee -a "$REPORT"
echo
echo "Audit complete. Report saved to: $REPORT"
