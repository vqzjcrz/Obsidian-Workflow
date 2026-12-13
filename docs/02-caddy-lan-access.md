# Step 2: LAN / Tailscale access with Caddy

Optional, but recommended: from home or over Tailscale you get a short path with no Cloudflare login, which is much faster for the streamed UI.

This assumes you already run Caddy with a wildcard site for `*.example.com` and the Cloudflare DNS plugin for certificates.

## 2.1 Add the blocks
Paste the two blocks from [`caddy/Caddyfile.snippet`](../caddy/Caddyfile.snippet) into your wildcard site, **above** the final catch-all `handle { abort }`, and replace `192.168.1.10` with your Docker host's IP.

```caddyfile
    @couchdb host couchdb.{$DOMAIN}
    handle @couchdb {
        reverse_proxy 192.168.1.10:5984
    }

    @obsidian host obsidian.{$DOMAIN}
    handle @obsidian {
        reverse_proxy https://192.168.1.10:3011 {
            transport http {
                tls_insecure_skip_verify
            }
        }
    }
```

The Obsidian block points at the container's **HTTPS** port (3011) on purpose. When the container only sees plain HTTP, some of the streaming UI's websocket URLs come out as `ws://`, and browsers block those on an HTTPS page (mixed content). That shows up as input lag and reconnect loops.

## 2.2 Reload Caddy
If Caddy runs as a container named `caddy`:
```bash
docker exec caddy caddy fmt /etc/caddy/Caddyfile --overwrite
docker exec caddy caddy reload --config /etc/caddy/Caddyfile
```
Use the path **inside** the container (`/etc/caddy/Caddyfile`), not the host path. If `fmt` fails with "read-only file system", the file is mounted `:ro`. Format it on the host instead:
```bash
docker run --rm -v /path/to/caddy:/w caddy:latest caddy fmt /w/Caddyfile --overwrite
```

## 2.3 Local DNS
Make `obsidian.example.com` and `couchdb.example.com` resolve to Caddy on your LAN, using a local DNS record or wildcard in Pi-hole, AdGuard, or your router. Later, Cloudflare creates **public** DNS records for the same names that point at the tunnel. Devices at home use Caddy, and everyone else goes through Cloudflare.

## 2.4 Verify
- `https://obsidian.example.com` from a LAN device shows the Obsidian UI (after basic auth).
- `https://couchdb.example.com/_utils` shows CouchDB's Fauxton login page.

Next: [Step 3: Cloudflare Tunnel + Access](03-cloudflare-tunnel-access.md)
