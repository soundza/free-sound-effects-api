#!/usr/bin/env bash
# Search soundza (https://soundza.com) for free sound effects, and download the
# first result if SOUNDZA_API_KEY is set. Search works without a key.
# Docs: https://soundza.com/developers
set -euo pipefail

QUERY="${1:-coin pickup}"
API="https://api.soundza.com/v1"

# Search: no key needed (up to 3 pages of 20 results without one).
RESULTS=$(curl -sfG "$API/sounds/search" \
  --data-urlencode "q=$QUERY" \
  --data-urlencode "type=sound_effect" \
  --data-urlencode "per_page=5")

echo "$RESULTS" | python3 -c '
import json, sys
for s in json.load(sys.stdin)["sounds"]:
    print(s["id"], s["title"], s["url"], sep="  ")
'

# Download: needs a free key from https://soundza.com/developers/keys
if [ -n "${SOUNDZA_API_KEY:-}" ]; then
  ID=$(echo "$RESULTS" | python3 -c 'import json, sys; print(json.load(sys.stdin)["sounds"][0]["id"])')
  # /file redirects to a short-lived link: -L follows it, -OJ saves it under its own name.
  curl -sfLOJ -w 'Saved %{filename_effective}\n' "$API/sounds/$ID/file" -H "Authorization: Bearer $SOUNDZA_API_KEY"
fi
