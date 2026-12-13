# Step 4: First device: create the vault and the sync database

The **web Obsidian** should be your first device and your source of truth. It runs around the clock, Claude writes there, and it reaches CouchDB over the internal Docker network.

> **One vault, one database, one first device.** The first device *creates* the remote database. Every other device *fetches* from it. If a second device rebuilds the database later, every other device locks itself (see [Troubleshooting](11-troubleshooting.md#the-remote-database-has-been-rebuilt-or-corrupted)).

## 4.1 Create the vault (in the web UI)
1. Open the web Obsidian → **Create new vault**.
2. **Name:** e.g. `Notes`.
3. **Location:** the file picker opens in `/config` (the container's home folder, which is saved to disk). Pick a folder **inside `/config`**, for example `/config/vaults`. Anything outside `/config` is lost when the container is recreated.
   - Pay attention to which folder is selected. The picker highlights `Desktop` by default, and clicking **Open** then creates the vault in `/config/Desktop/Notes`. That works too, but you need to know where it is.
4. Create the vault.

To see where the open vault really is from the host:
```bash
sudo cat /opt/stacks/obsidian/obsidian/config/.config/obsidian/obsidian.json
# the entry with "open":true is the live vault, path relative to /config
```

If you already have notes, copy them into that folder on the host *before* setting up LiveSync:
```bash
sudo cp -r ~/my-notes/. /opt/stacks/obsidian/obsidian/config/vaults/Notes/
sudo chown -R 1000:1000 /opt/stacks/obsidian/obsidian/config/vaults/Notes
```

## 4.2 Install Self-hosted LiveSync
Settings → **Community plugins** → **Turn on community plugins** → **Browse** → search **Self-hosted LiveSync** → **Install** → **Enable**.

## 4.3 Add the CouchDB connection
LiveSync settings → **🛰️ Remote Configuration** → under **Saved connections** tap **➕** → **CouchDB**:

| Field | Web Obsidian (first device) |
|---|---|
| URI | `http://obsidian-couchdb:5984` (internal Docker name, no Cloudflare) |
| Username / Password | CouchDB login from `.env` |
| Database name | `obsidian` (your choice, the same on every device) |
| Custom headers | *none* |

Run **Test** / **Check database configuration**. You can ignore its suggestions to change server settings, because `livesync.ini` already covers them.

## 4.4 Configure end-to-end encryption
In Remote Configuration → **E2EE Configuration** → **Configure** (the plain one, **not** "Configure And Change Remote"):

| Setting | Set to |
|---|---|
| End-to-End Encryption | **On** |
| Passphrase | your E2EE passphrase (new, random, stored in your password manager) |
| Property Encryption | **On** (also hides file names, paths and sizes) |
| Encrypt internal file properties | On (default) |
| **ID generation** | **Keep current configuration** (IDs derived from the passphrase, so there's no second secret to manage) |

About the ID generation options:
- *Keep current configuration:* simplest. Other devices only need the passphrase. If you ever change the passphrase, you have to rebuild the database (which you'd do anyway).
- *Generate a random ID key:* separates the IDs from the passphrase. You must then copy the **recovery code** (reopen the dialog → **Show current recovery code**) to every device with *Set an ID key → Import an ID recovery code*.

**Write down all five values.** Every device must match them exactly.

## 4.5 Create the remote database
Go back to the main LiveSync settings page → **Enable LiveSync**. When asked how to start, choose the option that **sets up / initialises the remote from this device** (first device). It creates the `obsidian` database and uploads the vault.

Check on the host:
```bash
cd /opt/stacks/obsidian && ~/obsidian-workflow/scripts/check-couchdb.sh obsidian
# _all_dbs should now include "obsidian"
```

## 4.6 Sync mode for the web Obsidian
LiveSync settings → **🔄 Sync Settings** → **Presets** → **LiveSync** → **Apply**. The web instance is always running, so instant two-way sync costs nothing.

## Status bar legend
LiveSync shows a status line such as `🛎 📲 🌐1 ⚡ (⏩↑ 1150) ↑ 1150 (3446) ↓ 0`:

| Symbol | Meaning |
|---|---|
| 🔗 / ⏰ / ✨ | Sync mode: LiveSync / periodic / on events |
| 🛎 | **No automatic sync enabled** (manual only). Normal right after a reset; turn a mode back on afterwards |
| 📲 | A long-running remote operation (reset, rebuild, fetch) is in progress |
| 🌐 N | N requests to CouchDB in flight |
| ⚡ | Connected and replicating |
| 💤 | Connected, idle |
| 🌀 | Starting |
| ⚓ | Not connected |
| ⚠ | Error. Check LiveSync's Logging pane |
| (⏩↑ N) | Fast-forward check: compared N entries with the server, skipping what it already has |
| ↑ sent (target) | Entries sent; the number in parentheses is the position it's working toward |
| ↓ received (target) | Same for downloads |

Next: [Step 5: Add your other devices](05-add-devices.md)
