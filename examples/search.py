"""Search soundza (https://soundza.com) for free sound effects, and download the
first result if SOUNDZA_API_KEY is set. Python 3.8+, standard library only.

Usage: python3 examples/search.py "coin pickup"
Docs: https://soundza.com/developers
"""
import json
import os
import ssl
import sys
import urllib.error
import urllib.parse
import urllib.request

API = "https://api.soundza.com/v1"
query = sys.argv[1] if len(sys.argv) > 1 else "coin pickup"
key = os.environ.get("SOUNDZA_API_KEY")

# Search: no key needed (up to 3 pages of 20 results without one).
params = urllib.parse.urlencode({"q": query, "type": "sound_effect", "per_page": 5})
try:
    with urllib.request.urlopen(f"{API}/sounds/search?{params}") as res:
        sounds = json.load(res)["sounds"]
except urllib.error.URLError as e:
    if isinstance(e.reason, ssl.SSLCertVerificationError):
        sys.exit(
            "Python can't verify HTTPS certificates. On macOS with Python from python.org, run\n"
            "'Install Certificates.command' in your Python folder under /Applications, then try again."
        )
    raise
if not sounds:
    sys.exit(f'No sounds for "{query}"')

for s in sounds:
    print(f'{s["id"]}  {s["title"]}  ({s["duration"]}s)  {s["url"]}')

# Download: needs a free key from https://soundza.com/developers/keys
if key:
    sound = sounds[0]
    req = urllib.request.Request(f'{API}/sounds/{sound["id"]}/file')
    # Unredirected, so the key isn't sent on to the storage host the file redirects to.
    req.add_unredirected_header("Authorization", f"Bearer {key}")
    name = f'{sound["url"].rsplit("/", 1)[-1]}.{sound.get("file_extension") or "wav"}'
    try:
        with urllib.request.urlopen(req) as res, open(name, "wb") as f:
            f.write(res.read())
    except urllib.error.HTTPError as e:
        # The API explains what went wrong, e.g. {"error": {"code": "invalid_key", ...}}.
        try:
            message = json.load(e)["error"]["message"]
        except Exception:
            message = e.reason
        sys.exit(f"Download failed (HTTP {e.code}): {message}")
    print(f"Saved {name}")
