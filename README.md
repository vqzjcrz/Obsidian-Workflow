# obsidian-workflow

A fully self-hosted Obsidian setup:

- **Self-hosted LiveSync** (CouchDB) keeps every device's vault in sync, end-to-end encrypted.
- **Obsidian in the browser** (linuxserver/obsidian, streamed with Selkies) gives you the real desktop app from any device.
- **Claude Code inside Obsidian** (Claudian plugin) lets an AI read and write notes in the vault, and the changes sync to your phone.
- **Cloudflare Tunnel + Cloudflare Access** expose both services publicly with no open ports, behind a login.
- **Caddy** serves the same services on your LAN or Tailscale.
- **Watchtower** keeps the containers up to date.

Everything in this repo is sanitized. Replace the placeholders listed below with your own values.

## Architecture

```mermaid
flowchart LR
    subgraph Devices
        P[Phone<br/>Obsidian app + LiveSync]
        B[Any browser]
    end

    subgraph Cloudflare
        A1[Access app<br/>obsidian.example.com<br/>email login]
        A2[Access app<br/>couchdb.example.com<br/>service token]
        T[Tunnel]
    end

    subgraph "Docker host (LAN)"
        C[cloudflared]
        CAD[Caddy<br/>LAN / Tailscale]
        subgraph "obsidian stack"
            O[obsidian<br/>Selkies web UI<br/>+ LiveSync + Claudian<br/>+ Claude Code]
            DB[(CouchDB)]
        end
    end

    B -- HTTPS --> A1 --> T --> C -- "https :3011" --> O
    P -- "HTTPS + CF service token headers" --> A2 --> T --> C -- "http :5984" --> DB
    O -- "http://obsidian-couchdb:5984" --> DB
    CAD -- ":3011 / :5984" --> O & DB
```

How a change flows: you, or Claude through Claudian, edit a note in the web Obsidian → its LiveSync plugin pushes it into CouchDB on the internal Docker network → the phone's LiveSync pulls it through Cloudflare, using a service token, the next time it syncs.

## Step-by-step guide

Follow these in order. Each step builds on the previous ones.

| # | Step | What you end up with |
|---|------|----------------------|
| 0 | [Prerequisites](docs/00-prerequisites.md) | Docker host, domain on Cloudflare, accounts |
| 1 | [Deploy CouchDB + web Obsidian](docs/01-deploy-stack.md) | Both containers running and healthy |
| 2 | [LAN access with Caddy](docs/02-caddy-lan-access.md) | `obsidian.example.com` / `couchdb.example.com` on LAN and Tailscale |
| 3 | [Public access: Cloudflare Tunnel + Access](docs/03-cloudflare-tunnel-access.md) | Login-protected public access, service token for sync |
| 4 | [First device: create the vault and the sync database](docs/04-first-device-livesync.md) | Encrypted CouchDB database seeded from the web vault |
| 5 | [Add the Android (or any other) device](docs/05-add-devices.md) | Phone syncing through Cloudflare |
| 6 | [Sync themes and settings (Customization Sync)](docs/06-customization-sync.md) | Same theme and plugins on every device |
| 7 | [Claude Code + Claudian inside Obsidian](docs/07-claude-code-claudian.md) | AI assistant that writes into the vault |
| 8 | [Keep Obsidian running (watchdog + hidden frame)](docs/08-keepalive.md) | Obsidian relaunches itself if its window is closed |
| 9 | [Streaming performance (Selkies tuning)](docs/09-streaming-performance.md) | Smooth, tear-free remote UI |
| 10 | [Automatic updates (Watchtower)](docs/10-watchtower.md) | Nightly container updates with notifications |
| 11 | [Troubleshooting](docs/11-troubleshooting.md) | Fixes for every problem hit while building this |
| 12 | [Maintenance and backups](docs/12-maintenance.md) | Routine tasks and recovery |

## Repository layout

```
.
├── README.md
├── docs/                         # step-by-step guide (start at 00)
├── stack/                        # the Obsidian + CouchDB compose project
│   ├── docker-compose.yml
│   ├── .env.example
│   ├── couchdb/local.d/livesync.ini
│   ├── custom-services.d/keepalive
│   └── claude/CLAUDE.md          # rules template for Claude Code
├── caddy/Caddyfile.snippet       # reverse-proxy blocks to add to your Caddyfile
├── watchtower/                   # auto-updater compose project
│   ├── docker-compose.yml
│   └── .env.example
└── scripts/                      # helper checks run on the Docker host
    ├── check-couchdb.sh
    ├── check-cors.sh
    └── backup-vault.sh
```

## Placeholders used throughout

| Placeholder | Meaning |
|---|---|
| `example.com` | Your domain (DNS on Cloudflare) |
| `192.168.1.10` | LAN IP of the Docker host running the stack |
| `/opt/stacks/obsidian` | Where the stack lives on the Docker host |
| `you@example.com` | The email address allowed through Cloudflare Access |
| `<team>` | Your Cloudflare Zero Trust team name |
| `livesync` | CouchDB admin username (choose your own) |
| `obsidian` | CouchDB database name for the vault (choose your own) |

Real secrets (passwords, the E2EE passphrase, Cloudflare service token, ntfy credentials) live only in `.env` files and in your password manager. The `.gitignore` keeps `.env` files and all data folders out of git.

## Ports used on the Docker host

| Port | Service | Notes |
|---|---|---|
| 5984 | CouchDB | Plain HTTP; Caddy / Cloudflare add HTTPS |
| 3010 | Obsidian web UI (HTTP) | Container port 3000, remapped to avoid clashes |
| 3011 | Obsidian web UI (HTTPS, self-signed) | Container port 3001; what the tunnel and Caddy use |

Change the left-hand side of any port mapping if it clashes with something already on your host (`ss -tlnp` shows what's in use).
