#!/usr/bin/env bash
# Copies the web Obsidian's vault(s) to a dated backup folder.
# Usage: sudo ./backup-vault.sh [/opt/stacks/obsidian] [/path/to/backups]
set -euo pipefail

STACK="${1:-/opt/stacks/obsidian}"
DEST="${2:-$HOME/obsidian-backups}"
CONFIG="$STACK/obsidian/config"
STAMP="$(date +%F-%H%M)"

mkdir -p "$DEST"

# Every folder that holds a .obsidian directory is a vault
mapfile -t VAULTS < <(find "$CONFIG" -maxdepth 4 -type d -name .obsidian -printf '%h\n')

if [[ ${#VAULTS[@]} -eq 0 ]]; then
  echo "No vaults found under $CONFIG" >&2
  exit 1
fi

for v in "${VAULTS[@]}"; do
  name="$(echo "${v#"$CONFIG"/}" | tr '/' '_')"
  out="$DEST/${name}-${STAMP}.tar.gz"
  tar -czf "$out" -C "$(dirname "$v")" "$(basename "$v")"
  echo "Backed up $v -> $out"
done

# Which vault is the one open in the web UI:
grep -o '"path":"[^"]*","ts":[0-9]*,"open":true' "$CONFIG/.config/obsidian/obsidian.json" 2>/dev/null \
  | sed 's/^/Open vault: /' || true
