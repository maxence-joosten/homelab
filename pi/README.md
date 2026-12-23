# Raspberry Pi 5

The always-on box: runs all self-hosted services as containers.

## Hardware

| Part | Details |
|------|---------|
| Board | Raspberry Pi 5, 8 GB, official 27 W PSU |
| Case / boot disk | Argon Neo 5 M.2, NVMe SSD (OS, Docker, all service configs) |
| Media storage | 2× external USB disk |
| Power | CyberPower UT650EG UPS (no data port, see `scripts/ups-watchdog/`) |

## In this folder

```
stacks/     Docker Compose stacks, one folder per stack
scripts/    Host scripts that are not (yet) managed by Ansible
```

Provisioning lives in the shared [`ansible/`](../ansible) folder
(inventory group `pi`).

## Roadmap

- [x] Base provisioning (packages, SSH hardening, ufw, Tailscale, Docker)
- [ ] Storage: reformat media disks, mount by UUID
- [ ] `core` stack: reverse proxy with HTTPS, SSO, dashboard, monitoring
- [ ] `media` stack: Jellyfin and friends
- [ ] `home` stack: Home Assistant
- [ ] CrowdSec (SSH + reverse proxy logs, firewall bouncer)
- [x] UPS watchdog: safe mode on power loss without a UPS data port
- [ ] RTC wake-up after a full shutdown
- [ ] Backups of `/srv/appdata` (local + off-site) and a tested restore
