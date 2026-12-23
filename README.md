# homelab

My self-hosted setup, kept as code: a fresh OS install plus one Ansible run
gets a machine back to a working state.

## Machines

| Folder | Machine | Role |
|--------|---------|------|
| [`pi/`](pi) | Raspberry Pi 5 | Always-on services (containers) |

Each machine has its own folder with its documentation, stacks and scripts.

## Layout

```
ansible/    Provisioning for all machines (shared roles, one inventory)
pi/         Raspberry Pi 5: docs, Docker Compose stacks, scripts
```

## Design principles

- **Everything as code.** No click-ops; every machine is disposable.
- **No public exposure.** Remote access only through Tailscale; nothing is port-forwarded.
- **Configs on fast local storage, media on separate disks.** A full media disk must never take services down.
- **Secrets stay out of git.** Ansible Vault for host secrets, untracked `.env` files for stacks.

## Usage

```bash
cd ansible
ansible-galaxy collection install -r requirements.yml
ansible-playbook site.yml --check --diff   # dry run
ansible-playbook site.yml                  # apply everything
ansible-playbook docker.yml                # one part only
```
