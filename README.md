# pi-homelab

Self-hosted services on a Raspberry Pi 5, fully reproducible from this repository:
a fresh OS install plus one Ansible run gets the box back to a working state.

## Hardware

| Part | Details |
|------|---------|
| Board | Raspberry Pi 5, 8 GB, official 27 W PSU |
| Case / boot disk | Argon Neo 5 M.2, NVMe SSD (OS, Docker, all service configs) |
| Media storage | 2× external USB HDD |
| Power | CyberPower UT650EG UPS (no data port, see *Power*) |

## Layout

```
ansible/     Host provisioning: OS, SSH, firewall, Tailscale, storage, Docker
stacks/      Docker Compose stacks, one folder per stack
docs/        Write-up / portfolio site (planned)
```

## Design principles

- **Everything as code.** No click-ops; the Pi is disposable.
- **No public exposure.** Remote access only through Tailscale; nothing is port-forwarded.
- **Configs on the NVMe, media on the HDDs.** A full media disk must never take services down.
- **Secrets stay out of git.** Ansible Vault for host secrets, untracked `.env` files for stacks.

## Usage

```bash
cd ansible
ansible-galaxy collection install -r requirements.yml
ansible-playbook site.yml --check --diff   # dry run
ansible-playbook site.yml                  # apply everything
ansible-playbook docker.yml                # one part only
```

## Roadmap

- [x] Base provisioning (packages, SSH hardening, ufw, Tailscale, Docker)
- [ ] Storage: reformat media disks, mount by UUID
- [ ] `core` stack: reverse proxy with HTTPS, SSO, dashboard, monitoring
- [ ] `media` stack: Jellyfin and friends
- [ ] `home` stack: Home Assistant
- [ ] CrowdSec (SSH + reverse proxy logs, firewall bouncer)
- [ ] UPS watchdog: graceful shutdown + RTC wake-up without a UPS data port
- [ ] Backups of `/srv/appdata` (local + off-site) and a tested restore
- [ ] Write-up site in `docs/`
