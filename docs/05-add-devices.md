# Step 5: Add Android (or any other) device

Devices outside the Docker host reach CouchDB through Cloudflare, sending the **service token** as custom headers.

## 5.1 Create an empty vault
Install Obsidian → **Create new vault** with the same name as the first device's vault (e.g. `Notes`). **Don't copy any notes in.** They come from the server.

## 5.2 Install the plugin
Settings → **Community plugins** → turn them on → **Browse** → **Self-hosted LiveSync** → **Install** → **Enable**.

## 5.3 Configure the connection manually
Open the plugin's settings. On the **Quick Setup** screen:
- **Don't** use **Connect with Setup URI** with a URI generated on the web Obsidian. It would carry the internal `http://obsidian-couchdb:5984` address, which only works inside the Docker host. The Setup-URI field also only accepts the long `obsidian://setuplivesync?settings=…` string, not a server address.
- Go to **🛰️ Remote Configuration** → **Saved connections** → **➕** → **CouchDB**:

| Field | Value |
|---|---|
| URI | `https://couchdb.example.com` |
| Username / Password | CouchDB login |
| Database name | the same as the first device (`obsidian`) |
| Custom headers | see below |

```
CF-Access-Client-Id: <client id>.access
CF-Access-Client-Secret: <client secret>
```

Tap **Test**. Results:

| Result | Fix |
|---|---|
| Success | Continue |
| *"The request was successful by API. But the native fetch API failed! Please check CORS settings"* | Turn on **Bypass OPTIONS requests to origin** in the couchdb Access app, **and** make sure the `[cors] headers` line in `livesync.ini` includes `cf-access-client-id, cf-access-client-secret`, then `docker compose restart couchdb`. Verify with `scripts/check-cors.sh`. |
| 403 / HTML page | Service token headers are wrong, or the `LiveSync token` policy (action **Service Auth**) isn't attached to the couchdb app |
| 401 | CouchDB username or password is wrong |

## 5.4 Match the encryption settings
**🛰️ Remote Configuration** → **E2EE Configuration** → **Configure**. Enter exactly the values from step 4.4: encryption on, the same passphrase, the same Property Encryption setting, and the same ID generation choice (if you chose the random key, import the recovery code here).

**Never tap "Configure And Change Remote"** on a new device. It rewrites the server data to match this (empty) device.

## 5.5 Pull the vault down
Go back to the main LiveSync page → **Enable LiveSync** → choose the option that **fetches from the remote** (e.g. "Fetch everything from remote" / "Reset synchronisation on this device"). **Never** pick rebuild or overwrite on a second device.

Keep the app open with the screen on until the status bar settles (📲 and ⏩ disappear, ⚡ becomes 💤). Android pauses apps in the background.

## 5.6 Sync settings for a phone
LiveSync settings → **🔄 Sync Settings**. Either apply a preset (**LiveSync** for instant sync with more battery use, **Periodic w/ batch** for less) or set it up like this:

| Setting | Value |
|---|---|
| Sync Mode | On events |
| Minimum interval | 2000 |
| Sync on Save | **On** |
| Sync on Editor Save | Off |
| Sync on File Open | **On** |
| Sync on Startup | **On** |
| Sync after merging file | **On** |
| Allow sleep during synchronisation | Off |
| Batch database update | Off |

Android doesn't sync in the background. The phone syncs while the app is open: on startup, when you open a file, and when you save. Run **Replicate now** from the command palette to force a sync.

## 5.7 Test
Edit a note in the web Obsidian, then open that note on the phone. The change should appear within a few seconds.

Next: [Step 6: Customization Sync](06-customization-sync.md)
