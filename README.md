# Free sound effects API: examples

Free sound effects and music for games, videos and apps, free for commercial use with no attribution. Search and download through the website, the API or the MCP server; AI generation is free up to a weekly limit.

Looking for a **Freesound API alternative**? Every sound here is free for commercial use with no attribution, so there's no per-sound license to track, and downloads take one API key instead of an OAuth flow.

This repo has short, working examples for the [soundza API and MCP server](https://soundza.com/developers). The full docs, limits and every search filter are on [soundza.com/developers](https://soundza.com/developers).

- **Search** works without a key (up to 3 pages of 20 results).
- **Downloading files** needs a free key from [soundza.com/developers/keys](https://soundza.com/developers/keys). Keep it on your server or build machine, never in a browser or a shipped game.
- **Base URL:** `https://api.soundza.com/v1`. Send your key as `Authorization: Bearer <key>`.

## curl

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

## JavaScript (Node 18+)

```js
const res = await fetch("https://api.soundza.com/v1/sounds/search?q=door+slam&type=sound_effect");
const { sounds } = await res.json();
for (const s of sounds) console.log(s.title, s.url);
```

Search and save a file, with no dependencies: [`examples/search.mjs`](examples/search.mjs).

```bash
node examples/search.mjs "door slam" ./sounds
```

## Python

```python
import json, urllib.request

url = "https://api.soundza.com/v1/sounds/search?q=footsteps+wood&type=sound_effect"
for s in json.load(urllib.request.urlopen(url))["sounds"]:
    print(s["title"], s["url"])
```

Search and save a file, standard library only: [`examples/search.py`](examples/search.py).

## Godot 4 (GDScript)

[`examples/godot/fetch_sounds.gd`](examples/godot/fetch_sounds.gd) is an editor script. Open it in the Script editor and run it with File > Run. It searches soundza and saves the sounds into `res://sounds/`, reading your key from the `SOUNDZA_API_KEY` environment variable so it stays out of your project. Then use them like any other audio file:

```gdscript
$AudioStreamPlayer.stream = load("res://sounds/coins-pickup.wav")
$AudioStreamPlayer.play()
```

## Phaser

Fetch sounds into your assets while you build, then load them as usual. See [`examples/phaser`](examples/phaser/README.md).

```js
this.load.audio("coin", "assets/sounds/coins-pickup.wav");
this.sound.play("coin");
```

## MCP server

Let Claude, Cursor or another agent search and add sounds for you. Setup for other apps is on [soundza.com/developers](https://soundza.com/developers#connect).

**Claude Code** (signs you in with one approval):

```bash
claude mcp add --transport http soundza https://mcp.soundza.com/mcp/oauth
```

**Cursor**: add this to `~/.cursor/mcp.json`. It reads your key from the environment, so it stays out of files you might commit.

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
