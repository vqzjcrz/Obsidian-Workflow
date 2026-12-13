# Step 3: Public access with Cloudflare Tunnel + Access

Goal:
- `obsidian.example.com` → the web UI, behind a **human login** (email code or SSO).
- `couchdb.example.com` → CouchDB, behind a **service token** that the LiveSync plugin sends as headers. The plugin can't complete a browser login, so a normal Access login would block sync.

> **Do the Access apps (3.2–3.5) right after adding the routes (3.1).** Until an Access app exists for a hostname, that hostname is public with only the app's own password in front of it.

## 3.1 Add the tunnel routes
Zero Trust → **Networks → Tunnels** → your tunnel → **Published application routes** (called "Public hostnames" in older dashboards) → **Add**.

| Subdomain | Domain | Service URL | Extra setting |
|---|---|---|---|
| `obsidian` | `example.com` | `https://192.168.1.10:3011` | Additional application settings → **TLS** → **Disable TLS certificate verification: ON** |
| `couchdb` | `example.com` | `http://192.168.1.10:5984` | none |

Notes:
- Obsidian uses `https://` to port **3011** because the container serves HTTPS itself. Plain `http://` to 3011 fails with a 502. The self-signed certificate is why verification has to be off.
- CouchDB stays `http://`, because CouchDB itself only speaks HTTP. The browser and phone still use HTTPS to Cloudflare, so the path is: phone → **https** → Cloudflare → tunnel → **http** → CouchDB.
- If saving fails with "record already exists", delete the existing `obsidian`/`couchdb` record under **DNS → Records** and add the route again.

## 3.2 Create the service token (for LiveSync)
Zero Trust → **Access → Service credentials → Service Tokens** → **Create service token**.
- Name: `livesync`
- Duration: Non-expiring, or a long duration with a reminder to rotate.
- **Copy the Client ID and Client Secret now.** The secret is shown only once. Store both in your password manager.

## 3.3 Create the "Allow me" policy
Zero Trust → **Access → Policies** → **Add a policy** (or create it inside the app in 3.4):
- Policy name: `Allow me`
- Action: **Allow**
- Include → Selector **Emails** → `you@example.com` (press Enter so it becomes a chip)
- Leave MFA override, purpose justification, temporary authentication, and the RDP connection settings at their defaults.

## 3.4 Access application: obsidian
Zero Trust → **Access → Applications** → **Add an application** → **Self-hosted and private** → Continue.
- **Destinations → Public hostname:** subdomain `obsidian`, domain `example.com`, path empty.
- **Browser rendering (RDP/SSH/VNC):** off.
- **Access policies:** add `Allow me`.
- **Authentication:** One-time PIN is the default with no setup. See 3.6 for a better option.
- **Session duration:** 24 hours up to 1 month. Longer means fewer logins. If the session expires while the tab is open, the stream gets stuck in a reconnect loop until you reload.
- Before **Create**, the **Preview** box must show Sources, the `Allow me` policy, and `obsidian.example.com`. If it says "No policies added" or "No destinations assigned", the app protects nothing.

## 3.5 Access application: couchdb
Same flow, with these differences:
- **Destination:** `couchdb` . `example.com`
- **Policies:**
  1. New policy `LiveSync token`: Action **Service Auth**, Include → **Service Token** → `livesync`
  2. `Allow me` (optional), so you can open `https://couchdb.example.com/_utils` in a browser.
- **Additional settings → CORS:** turn on **Bypass OPTIONS requests to origin**.
  - The mobile app sends a CORS preflight (`OPTIONS`) *without* the token headers before each request. Without the bypass, Access rejects it and LiveSync reports a CORS error. CouchDB still requires its own login on every real request.

## 3.6 (Recommended) Use a passkey login instead of emailed codes
Email one-time PINs can fail to arrive. Cloudflare doesn't send a code if the email doesn't match an Allow policy, the address can end up on a suppression list after earlier bounces, and some mailboxes filter Cloudflare's emails. The login page says "code sent" in all of these cases.

If you self-host an OIDC provider with passkeys (Pocket ID, Authentik, Authelia, Keycloak):
1. In your provider, create an OIDC client with the redirect URL `https://<team>.cloudflareaccess.com/cdn-cgi/access/callback`.
2. Zero Trust → **Settings → Authentication → Login methods → Add new → OpenID Connect**. Fill in the client ID and secret, plus the auth, token, and certs URLs from `https://<your-idp>/.well-known/openid-configuration`. Scopes: `openid email profile`.
3. In the `obsidian` app → Authentication, select the new provider (and optionally turn on **Apply instant authentication**).
4. Keep the `Allow me` policy. Your provider passes your email to Cloudflare, so the same rule still matches.

## 3.7 Verify
From a device **off** your network (phone on cellular, Tailscale off):
- `https://obsidian.example.com` → Cloudflare login → Obsidian UI.
- Run the CORS check from any machine:
  ```bash
  ./scripts/check-cors.sh couchdb.example.com
  ```
  You want `HTTP/2 204` with your origin in `access-control-allow-origin`, and an `x-couch-request-id` header.

Next: [Step 4: First device and the sync database](04-first-device-livesync.md)
