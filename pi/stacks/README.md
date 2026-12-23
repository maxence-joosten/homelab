# Stacks

One folder per Compose stack, each with a `compose.yml` and an untracked `.env`
(see `.env.example`). All persistent data goes under `/srv/appdata/<service>`.

Planned:

- `core/`: reverse proxy, SSO, dashboard, monitoring
- `media/`: Jellyfin, *arr apps, download client
- `home/`: Home Assistant, MQTT, Zigbee2MQTT

Note: ports published by Docker bypass ufw. Services bind to `127.0.0.1` and are
reached through the reverse proxy.
