# Testing checklist

Run these checks in your own Ubuntu VM and record the actual output/date.

- [ ] `bash -n scripts/*.sh` completes without syntax errors.
- [ ] `./scripts/security_audit.sh` creates a report under `reports/`.
- [ ] `sudo ufw status verbose` shows the intended rules after firewall setup.
- [ ] `sudo fail2ban-client status sshd` shows the SSH jail after setup.
- [ ] `sudo sshd -t` reports no configuration errors after SSH hardening.
- [ ] Confirm you can still access the VM console and your non-root sudo account.

Never test failed-login bans against a server you do not own or administer.
