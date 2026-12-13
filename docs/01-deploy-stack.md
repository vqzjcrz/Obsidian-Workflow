# Step 1: Deploy CouchDB + web Obsidian

## 1.1 Copy the stack to the host
```bash
sudo mkdir -p /opt/stacks/obsidian
sudo chown "$USER": /opt/stacks/obsidian
git clone https://github.com/<you>/obsidian-workflow.git ~/obsidian-workflow
cp -r ~/obsidian-workflow/stack/. /opt/stacks/obsidian/
cd /opt/stacks/obsidian
```

You should now have:
```
/opt/stacks/obsidian
├── docker-compose.yml
├── .env.example
├── couchdb/local.d/livesync.ini
├── custom-services.d/keepalive
└── claude/CLAUDE.md
```

## 1.2 Create `.env`
```bash
cp .env.example .env
nano .env        # set COUCHDB_PASSWORD (and OBSIDIAN_USER / OBSIDIAN_PASSWORD)
chmod 600 .env
```

## 1.3 Fix ownership of the watchdog script
linuxserver images only run custom services that are **owned by root** and executable:
```bash
sudo chown root:root custom-services.d/keepalive
sudo chmod 755 custom-services.d/keepalive
```
(What it does is explained in [step 8](08-keepalive.md).)

## 1.4 Start it
```bash
docker compose up -d
docker compose ps
```
- `obsidian-couchdb` should show **healthy** within about 30 seconds. `obsidian` waits for it, then starts.
- The first pull of the Obsidian image is large, so give it a few minutes.

## 1.5 Verify
```bash
# CouchDB answers and accepts your login (run from /opt/stacks/obsidian so it finds .env)
~/obsidian-workflow/scripts/check-couchdb.sh
# expected: {"status":"ok"...}  and  ["_replicator","_users"]

# Web UI is up (self-signed HTTPS)
curl -sk -o /dev/null -w '%{http_code}\n' https://localhost:3011
# expected: 200 or 401 (401 = basic auth is on, which is fine)
```

Open `https://192.168.1.10:3011` in a browser on your LAN, accept the self-signed certificate, and log in with `OBSIDIAN_USER`/`OBSIDIAN_PASSWORD`. You should see Obsidian's vault picker. **Don't create a vault yet.** That happens in step 4.

## Why the config looks the way it does
| Setting | Reason |
|---|---|
| CouchDB healthcheck uses `-u user:pass` | `require_valid_user = true` makes even `/_up` return 401 without a login, and an unauthenticated check marks the container unhealthy forever |
| `$$COUCHDB_USER` in the healthcheck | `$$` stops Compose from filling in the variable, so the shell inside the container reads it |
| `local.d` mounted as a folder | CouchDB writes its hashed admin password there; it must be writable |
| Obsidian ports remapped to 3010/3011 | 3000/3001 are common defaults (dashboards, Uptime Kuma) and clash easily |
| `shm_size: 1gb` | Chromium/Electron inside the container needs shared memory |
| `/config` volume | The container's home folder. Vaults, plugins, the Claude Code install and its login all live here and survive updates |

Next: [Step 2: LAN access with Caddy](02-caddy-lan-access.md)
