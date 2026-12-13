#!/usr/bin/env bash
# Sends the same CORS preflight the Obsidian mobile app sends, through Cloudflare.
# Usage: ./check-cors.sh couchdb.example.com [origin]
#   origin defaults to capacitor://localhost (iOS); use http://localhost for Android.
set -euo pipefail

HOST="${1:?usage: $0 couchdb.example.com [origin]}"
ORIGIN="${2:-capacitor://localhost}"

curl -si -X OPTIONS "https://$HOST/" \
  -H "Origin: $ORIGIN" \
  -H "Access-Control-Request-Method: GET" \
  -H "Access-Control-Request-Headers: authorization,cf-access-client-id,cf-access-client-secret" \
  | sed -n '1,20p'

cat <<'EOF'

Expected:
  HTTP/2 204
  access-control-allow-origin: <your origin>
  access-control-allow-headers: authorization,cf-access-client-id,cf-access-client-secret
  x-couch-request-id: ...        <- proves CouchDB (not Cloudflare Access) answered

403 or a redirect to *.cloudflareaccess.com  -> turn on "Bypass OPTIONS requests to origin"
                                                in the couchdb Access app (docs/03).
200 without the cf-access headers allowed   -> fix the [cors] headers line in livesync.ini.
EOF
