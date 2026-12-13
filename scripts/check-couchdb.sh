#!/usr/bin/env bash
# Quick health check for the LiveSync CouchDB.
# Run on the Docker host from the stack folder:  ../scripts/check-couchdb.sh
# Reads COUCHDB_USER / COUCHDB_PASSWORD from ./.env
set -euo pipefail

ENV_FILE="${ENV_FILE:-.env}"
DB="${1:-obsidian}"
URL="${COUCHDB_URL:-http://localhost:5984}"

if [[ ! -f "$ENV_FILE" ]]; then
  echo "No $ENV_FILE here. Run this from the stack folder or set ENV_FILE=/path/to/.env" >&2
  exit 1
fi
# shellcheck disable=SC1090
source "$ENV_FILE"
AUTH="$COUCHDB_USER:$COUCHDB_PASSWORD"

echo "== /_up"
curl -fsS -u "$AUTH" "$URL/_up"; echo

echo "== databases (anything not starting with _ is a vault)"
curl -fsS -u "$AUTH" "$URL/_all_dbs"; echo

echo "== $DB: document count and update sequence"
if curl -fsS -u "$AUTH" "$URL/$DB" >/tmp/couch_db_info.json 2>/dev/null; then
  grep -oE '"(doc_count|update_seq)":"?[0-9]+' /tmp/couch_db_info.json | tr '\n' ' '; echo
  echo "(make an edit on a device, run again: update_seq should increase)"
else
  echo "Database '$DB' does not exist yet. Your first device creates it (docs/04)."
fi
