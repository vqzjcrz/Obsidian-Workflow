# Step 10: Automatic updates with Watchtower

One Watchtower instance per Docker host updates every container on that host.

> The original `containrrr/watchtower` was archived in December 2025 and doesn't work with newer Docker versions. Use the maintained fork **`nickfedor/watchtower`**. It's a drop-in replacement: same flags, environment variables and labels.

## 10.1 Deploy
```bash
sudo mkdir -p /opt/stacks/watchtower
sudo cp ~/obsidian-workflow/watchtower/docker-compose.yml /opt/stacks/watchtower/
cd /opt/stacks/watchtower
```
- **With ntfy notifications:** copy `.env.example` to `.env`, fill it in, and set the ntfy URL in the compose file.
- **Without notifications:** delete the two `WATCHTOWER_NOTIFICATION*` lines.

```bash
docker compose up -d
docker logs watchtower     # shows the schedule and how many containers it watches
```

Already running the old image? Change `image:` to `nickfedor/watchtower:latest` and run `docker compose up -d`.

## 10.2 What's safe to auto-update
| Container | Auto-update? |
|---|---|
| `obsidian` | Yes. `/config` (vaults, plugins, Claude Code + login, keepalive) survives. It restarts at 4 AM and LiveSync resumes |
| `obsidian-couchdb` (`couchdb:3`) | Yes. Stays on major version 3 |
| Locally built images (e.g. a custom Caddy with DNS plugins) | Exclude. Watchtower can't pull them and just logs warnings |
| Databases on an unpinned tag (e.g. `postgres:latest`) | Pin a major version or exclude. Major upgrades need migrations |

Exclude a container with this label:
```yaml
    labels:
      - com.centurylinklabs.watchtower.enable=false
```

Next: [Troubleshooting](11-troubleshooting.md)
