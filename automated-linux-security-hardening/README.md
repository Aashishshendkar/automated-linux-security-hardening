# Automated Linux Security & Hardening System

A local, beginner-friendly Linux administration project that audits an Ubuntu server and applies selected security controls through Bash.

## Project goals
- Check important Linux security settings.
- Create a timestamped audit report.
- Configure UFW firewall with a safe SSH allowance.
- Install and configure Fail2ban.
- Back up SSH configuration before making changes.
- Keep potentially disruptive SSH hardening separate and opt-in.

## Requirements
- Ubuntu Server 22.04/24.04 (or a compatible Ubuntu release)
- Bash
- `sudo` privileges
- Internet access only to install Ubuntu packages (no cloud account required)

## Repository layout
```text
automated-linux-security-hardening/
├── README.md
├── LICENSE
├── .gitignore
├── scripts/
│   ├── security_audit.sh
│   ├── setup_firewall.sh
│   ├── setup_fail2ban.sh
│   └── harden_ssh.sh
├── reports/
│   └── .gitkeep
└── docs/
    └── TESTING.md
```

## Quick start

1. Review every script before running it.
2. Make scripts executable:
   ```bash
   chmod +x scripts/*.sh
   ```
3. Run the read-only audit first:
   ```bash
   ./scripts/security_audit.sh
   ```
4. Apply firewall configuration:
   ```bash
   sudo ./scripts/setup_firewall.sh
   ```
5. Install and configure Fail2ban:
   ```bash
   sudo ./scripts/setup_fail2ban.sh
   ```

## SSH hardening warning
`scripts/harden_ssh.sh` is intentionally separate. It backs up the SSH daemon configuration and validates it before restart, but changing SSH settings can lock you out of a remote server. Use it only in your local VM console, confirm you have a working non-root sudo user and SSH key access, and keep the VM console open. Do not run it on a production server without an approved change plan.

## What the scripts do
| Script | Purpose |
|---|---|
| `security_audit.sh` | Read-only checks and report generation |
| `setup_firewall.sh` | Allows SSH before enabling UFW, then enables firewall |
| `setup_fail2ban.sh` | Installs Fail2ban and enables SSH jail |
| `harden_ssh.sh` | Backs up config, disables root/password login only after interactive confirmation, validates config |

## Evidence for your portfolio
After testing, add your own screenshots and real results:
- Ubuntu version and hostname (hide personal details if needed)
- Audit report output
- UFW status
- Fail2ban status
- SSH configuration validation output

Do not claim performance percentages or business impact unless you measured them. This is a learning lab, not a production-certified security product.

## License
MIT. See `LICENSE`.
