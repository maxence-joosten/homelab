# Stacks

One folder per Compose stack, each with a `compose.yml` and an untracked `.env`
(see `.env.example`). All persistent data goes under `/srv/appdata/<service>`.

Planned:

- `core/`: reverse proxy, SSO, dashboard, monitoring
- `media/`: Jellyfin, *arr apps, download client
- `home/`: Home Assistant, MQTT, Zigbee2MQTT

Containers run on Podman. Note: ports published by rootful containers bypass ufw
(they are NAT'ed before ufw sees them). Services bind to `127.0.0.1` and are
reached through the reverse proxy.
