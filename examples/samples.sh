#!/usr/bin/env bash
# List soundza's free sample sounds and download one, with no key and no
# account. 20 sounds work this way; everything else needs a free key.
# Docs: https://soundza.com/developers
set -euo pipefail

QUERY="${1:-coin}"
API="https://api.soundza.com/v1"

# The sample set, filtered to sounds matching every word of QUERY.
RESULTS=$(curl -sfG "$API/sounds/samples" --data-urlencode "q=$QUERY")

echo "$RESULTS" | python3 -c '
import json, sys
for s in json.load(sys.stdin)["sounds"]:
    print(s["id"], s["title"], s["url"], sep="  ")
'

# Download the first one. No Authorization header: a sample's download_url
# works without a key. -L follows the redirect, -OJ saves it under its own name.
URL=$(echo "$RESULTS" | python3 -c 'import json, sys; print(json.load(sys.stdin)["sounds"][0]["download_url"])')
curl -sfLOJ -w 'Saved %{filename_effective}\n' "$URL"
