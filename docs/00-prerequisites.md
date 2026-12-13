# Step 0: Prerequisites

## Hardware / host
- A Linux **Docker host** that's always on: a VM, LXC, mini PC, or server. This guide was built on a Debian VM under Proxmox.
  - About 2 GB RAM for the stack (the web Obsidian uses 1–2 GB, CouchDB is small).
  - Disk: your vault size × ~3 (CouchDB keeps revisions and chunks) plus a few GB for the container image.
- Docker Engine with the Compose plugin (`docker compose version` works).

## Accounts and services
| Need | Used for |
|---|---|
| A domain with DNS on **Cloudflare** | Tunnel hostnames + Caddy wildcard certificate |
| **Cloudflare Zero Trust** (free plan) | Tunnel + Access login + service token |
| `cloudflared` running somewhere on your LAN, with a tunnel | Public access without opening ports |
| **Caddy** with the Cloudflare DNS plugin (optional) | HTTPS on the LAN / Tailscale |
| **Tailscale** (optional) | Fast private remote access |
| **Claude Pro or Max** subscription (optional) | Claude Code inside Obsidian (step 7) |
| A password manager | Storing the CouchDB password, E2EE passphrase, service token |

If you don't have cloudflared or Caddy yet, set them up first. This guide only shows the parts specific to Obsidian.

## Decide these values now
Write them into your password manager as you go:

| Value | Example | Where it's used |
|---|---|---|
| CouchDB username / password | `livesync` / random | `.env`, every LiveSync device |
| CouchDB **database name** | `obsidian` | every LiveSync device (must match) |
| **E2EE passphrase** | random, 24+ chars | every LiveSync device (must match, unrecoverable) |
| Public hostnames | `obsidian.example.com`, `couchdb.example.com` | Caddy, Cloudflare |
| Allowed login email | `you@example.com` | Cloudflare Access policy |

Generate random secrets with:
```bash
openssl rand -base64 24
```

## Check for port clashes
The stack publishes **5984**, **3010** and **3011** on the host. Check that nothing else uses them:
```bash
ss -tlnp | grep -E ':(5984|3010|3011)\b' || echo "all free"
```
If one is taken, change the left side of that mapping in `stack/docker-compose.yml` and use your new port everywhere this guide says 3011 or 5984.

Next: [Step 1: Deploy the stack](01-deploy-stack.md)
