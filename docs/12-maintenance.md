# Maintenance and backups

## What to back up
| Path on the host | Contains | Priority |
|---|---|---|
| `/opt/stacks/obsidian/obsidian/config/<vault path>` | Your notes (the real files) | **Critical** |
| `/opt/stacks/obsidian/.env` | CouchDB credentials | High (or keep in a password manager) |
| `/opt/stacks/obsidian/obsidian/config/.claude/` | Claude Code rules + login | Low (re-login is easy) |
| `/opt/stacks/obsidian/couchdb/data/` | Sync database | Low. It can be rebuilt from any device's files |

The E2EE passphrase and the Cloudflare service token belong in your password manager. Without the passphrase, the CouchDB data can't be decrypted.

LiveSync's revision history is **not** a backup. Use a real backup tool (Backrest/restic, Proxmox backups, etc.) on the vault folder, or the quick script:
```bash
sudo ~/obsidian-workflow/scripts/backup-vault.sh /opt/stacks/obsidian ~/obsidian-backups
```

## Routine tasks
| When | Task |
|---|---|
| Before any big LiveSync operation | `backup-vault.sh` |
| Monthly | LiveSync → 🎛️ Maintenance → **Perform Garbage Collection** to drop unused chunks |
| Occasionally | Check `docker logs watchtower` / ntfy for failed updates |
| Yearly, or if leaked | Rotate the Cloudflare service token: create a new one, update the policy and every device's custom headers, delete the old one |
| If you change the E2EE passphrase | Rebuild from the source device and re-fetch on all others (same as the "rebuilt" fix in Troubleshooting) |

## Rules that prevent most problems
1. **One source of truth.** Only the web Obsidian ever rebuilds or overwrites the server. Every other device only fetches.
2. **Never apply LiveSync's own settings across devices** through Customization Sync.
3. **Keep Claude's rules in `/config/.claude/CLAUDE.md`**, not inside the vault.
4. **Close the web UI tab** when you're done, especially on mobile data.
5. **Use the native app for quick notes** and the web Obsidian for Claude.

## Updating Claude Code
Claude Code updates itself inside `/config/.local`. To force an update:
```bash
docker exec -it -u abc -e HOME=/config obsidian /config/.local/bin/claude update
```

## Removing everything
```bash
cd /opt/stacks/obsidian && docker compose down
# then delete the Cloudflare routes + Access apps + service token,
# the Caddy blocks, and finally (after a backup) /opt/stacks/obsidian
```
