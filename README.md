# Free sound effects API: examples

Free sound effects and music for games, videos and apps, free for commercial use with no attribution. Search and download through the website, the API or the MCP server; AI generation is free up to a weekly limit.

Looking for a **Freesound API alternative**? Every sound here is free for commercial use with no attribution, so there's no per-sound license to track, and downloads take one API key instead of an OAuth flow.

This repo has short, working examples for the [soundza API and MCP server](https://soundza.com/developers). The full docs, limits and every search filter are on [soundza.com/developers](https://soundza.com/developers).

- **Try it with no key:** 20 sample sounds list and download as full files with no key and no account. Search works without a key too (up to 3 pages of 20 results).
- **Everything else** needs a free key from [soundza.com/developers/keys](https://soundza.com/developers/keys), or one sign-in through the MCP server. Keep a key on your server or build machine, never in a browser or a shipped game.
- **Base URL:** `https://api.soundza.com/v1`. Send your key as `Authorization: Bearer <key>`.

## Try it with no key

Twenty sample sounds download as real files with no key: a coin pickup, jump, UI click, success, error, notification, punch, explosion, laser, power-up, door, footstep, whoosh, transition, level complete, game over, pop, sparkle, an ambience loop and a music bed. They're released under CC0 at their source.

```bash
# List them (add ?q=coin to filter)
curl "https://api.soundza.com/v1/sounds/samples"

# Download one: no Authorization header. -L follows the redirect, -OJ saves it under its own name.
curl -LOJ "https://api.soundza.com/v1/sounds/cmukc8kdxfng4cdvohnilvz9l/file"
```

Full script: [`examples/samples.sh`](examples/samples.sh).

The list comes back like this (one sound shown, trimmed):

```json
{
  "q": null,
  "total": 20,
  "sounds": [
    {
      "id": "cmukc8kdxfng4cdvohnilvz9l",
      "url": "https://soundza.com/sound/bright-coin-pickup",
      "title": "Bright Coin Pickup",
      "description": "A bright, metallic chime that rings out instantly—classic arcade-style coin collection sound. Perfect for game pickups and reward feedback.",
      "type": "sound_effect",
      "duration": 0.14,
      "tags": ["coin", "game", "arcade", "8-bit", "retro", "metallic"],
      "file_extension": "wav",
      "download_url": "https://api.soundza.com/v1/sounds/cmukc8kdxfng4cdvohnilvz9l/file",
      "license": { "name": "Soundza Standard License", "url": "https://soundza.com/license" }
    }
  ],
  "note": "These 20 sample sounds are released under CC0 at their source and download as full files with no key: fetch each download_url. Every other sound is free for commercial use, no attribution, and its file needs a free key.",
  "keys_url": "https://soundza.com/developers/keys"
}
```

Any other sound's file needs a key; without one you get `401 missing_key`.

## Let your agent do it: Claude Code or Cursor

The MCP server lets Claude Code, Cursor or another agent search and add sounds for you. In Claude Code you sign in once in the browser, with no key to copy. Setup for other apps is on [soundza.com/developers](https://soundza.com/developers#connect).

**Claude Code:**

```bash
claude mcp add --transport http soundza https://mcp.soundza.com/mcp/oauth
```

**Cursor:** add this to `~/.cursor/mcp.json`, with a free key from [soundza.com/developers/keys](https://soundza.com/developers/keys) in your `SOUNDZA_API_KEY` environment variable. It reads the key from your environment, so it stays out of files you might commit.

```json
{
  "mcpServers": {
    "soundza": {
      "url": "https://mcp.soundza.com/mcp",
      "headers": { "Authorization": "Bearer ${env:SOUNDZA_API_KEY}" }
    }
  }
}
```

Then ask for what you need, like "add a coin pickup and a jump sound to my game". Without signing in, the agent can still search and download the 20 sample sounds.

## With a key: scripts and engines

These use a free key from [soundza.com/developers/keys](https://soundza.com/developers/keys) to download. Their searches work without one.

### curl

```bash
curl "https://api.soundza.com/v1/sounds/search?q=coin+pickup&type=sound_effect&per_page=5"

# With a key: /file redirects to the file. -L follows it, -OJ saves it under its own name.
curl -LOJ "https://api.soundza.com/v1/sounds/SOUND_ID/file" -H "Authorization: Bearer $SOUNDZA_API_KEY"
```

Full script: [`examples/search.sh`](examples/search.sh).

A search returns JSON like this (one result shown, trimmed):

```json
{
  "page": 1,
  "per_page": 2,
  "total_results": 119,
  "next_page": "https://api.soundza.com/v1/sounds/search?q=coin+pickup&type=SOUND_EFFECT&page=2&per_page=2",
  "sounds": [
    {
      "id": "cmwx9eplk00em08jpj1lh18wc",
      "url": "https://soundza.com/sound/coins-pickup",
      "title": "Coins Pickup",
      "description": "A bright, metallic jingling of coins being collected or dropped. Ideal for game pickups, UI feedback, and reward moments.",
      "type": "sound_effect",
      "duration": 1.02,
      "tags": ["coin", "game", "notification", "metallic", "bright"],
      "file_extension": "wav",
      "license": { "name": "Soundza Standard License", "url": "https://soundza.com/license" }
    }
  ]
}
```

### JavaScript (Node 18+)

```js
const res = await fetch("https://api.soundza.com/v1/sounds/search?q=door+slam&type=sound_effect");
const { sounds } = await res.json();
for (const s of sounds) console.log(s.title, s.url);
```

Search and save a file, with no dependencies: [`examples/search.mjs`](examples/search.mjs).

```bash
node examples/search.mjs "door slam" ./sounds
```

### Python

```python
import json, urllib.request

url = "https://api.soundza.com/v1/sounds/search?q=footsteps+wood&type=sound_effect"
for s in json.load(urllib.request.urlopen(url))["sounds"]:
    print(s["title"], s["url"])
```

Search and save a file, standard library only: [`examples/search.py`](examples/search.py).

### Godot 4 (GDScript)

[`examples/godot/fetch_sounds.gd`](examples/godot/fetch_sounds.gd) is an editor script. Open it in the Script editor and run it with File > Run. It searches soundza and saves the sounds into `res://sounds/`, reading your key from the `SOUNDZA_API_KEY` environment variable so it stays out of your project. Then use them like any other audio file:

```gdscript
$AudioStreamPlayer.stream = load("res://sounds/coins-pickup.wav")
$AudioStreamPlayer.play()
```

### Phaser

Fetch sounds into your assets while you build, then load them as usual. See [`examples/phaser`](examples/phaser/README.md).

```js
this.load.audio("coin", "assets/sounds/coins-pickup.wav");
this.sound.play("coin");
```

## Building an app with a sound picker?

Your app can search soundza from your server and let users add sounds, with either your app's own key or each user's free key. [soundza.com/developers/integrate](https://soundza.com/developers/integrate) explains both.

## Agent skill

Prefer a skill to an MCP server? Our skill teaches Claude Code, Cursor and other agents to list the sounds a project needs, let you pick from previews, and download only what you chose:

```bash
npx skills add soundza/soundza-mcp
```

## What you can do with the sounds

You can use every sound for free in personal and commercial projects, with no attribution. You can't resell or share a sound unmodified on its own, or use the sounds to train AI. The full terms are the [Soundza Standard License](https://soundza.com/license), and the API rules (storage, rate limits, removals) are in the [developer docs](https://soundza.com/developers).

## Giving credit

We'd appreciate a link back to https://soundza.com once other people can see what you made. Pick whatever fits your project: "Powered by soundza" next to your sound picker plus a link on your site, a thank-you wherever you share your game, or a line in your video description. There's more at https://soundza.com/developers#credit.

## License

The example code in this repo is MIT licensed (see [LICENSE](LICENSE)). The sounds themselves are covered by the [Soundza Standard License](https://soundza.com/license).
