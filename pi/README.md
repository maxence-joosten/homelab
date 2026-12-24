# Raspberry Pi 5

The always-on box: runs all self-hosted services as containers.

## Hardware

| Part | Details |
|------|---------|
| Board | Raspberry Pi 5, 8 GB, official 27 W PSU |
| Case / boot disk | Argon Neo 5 M.2, NVMe SSD (OS, containers, all service configs) |
| Media storage | 2× external USB disk |
| Power | CyberPower UT650EG UPS (no data port, see `scripts/ups-watchdog/`) |

## In this folder

```
stacks/     Compose stacks, one folder per stack
scripts/    Host scripts that are not (yet) managed by Ansible
```

Provisioning lives in the shared [`ansible/`](../ansible) folder
(inventory group `pi`).

## Scripts

| Script | What it does |
|--------|--------------|
| [`ups-watchdog`](scripts/ups-watchdog) | Detects a power cut by pinging devices that are not on the UPS; puts the Pi in safe mode after 15 min |
| [`disk-guard`](scripts/disk-guard) | Stops qBittorrent downloads when a disk drops below its minimum free space, resumes them when there is room again |
| [`notify-new`](scripts/notify-new) | Radarr/Sonarr custom script: "new movie / new episode" ntfy message with the metadata title |
| [`smartd-ntfy`](scripts/smartd-ntfy) | `smartd` config and alert hook: SMART problems and self-test failures go to ntfy |

All alerts go to a self-hosted [ntfy](https://ntfy.sh) topic.

These scripts run on the current (pre-rebuild) setup, which still uses Docker.
They get ported to Podman as part of the rebuild.

## Roadmap

- [ ] Base provisioning with Ansible (packages, SSH hardening, ufw, Tailscale): roles written, not yet run on hardware
- [ ] Container runtime: Podman (Quadlets as systemd units, rootless where possible)
- [ ] Storage: reformat media disks, mount by UUID
- [ ] `core` stack: reverse proxy with HTTPS, SSO, dashboard, monitoring
- [ ] `media` stack: Jellyfin and friends
- [ ] `home` stack: Home Assistant
- [ ] CrowdSec (SSH + reverse proxy logs, firewall bouncer)
- [x] UPS watchdog: safe mode on power loss without a UPS data port (current setup)
- [x] Disk guard, SMART alerts and new-media notifications via ntfy (current setup)
- [ ] RTC wake-up after a full shutdown
- [ ] Backups of `/srv/appdata` (local + off-site) and a tested restore
