# Phaser

Keep your soundza key off the browser. Fetch the sounds while you build, save
them into your game's assets, and load them like any other audio file.

**1. Save a few sounds into your assets** (needs a free key from
[soundza.com/developers/keys](https://soundza.com/developers/keys)):

```bash
export SOUNDZA_API_KEY=sz_live_...
node ../search.mjs "coin pickup" public/assets/sounds
node ../search.mjs "jump" public/assets/sounds
```

**2. Load and play them in Phaser 3:**

```js
class Level extends Phaser.Scene {
  preload() {
    // File names come from each sound's page slug on soundza.com.
    this.load.audio("coin", "assets/sounds/coins-pickup.wav");
  }

  create() {
    this.input.keyboard.on("keydown-SPACE", () => this.sound.play("coin"));
  }
}
```

The sounds are free for commercial use with no attribution, so you can ship
them in a game you sell. You can't resell them on their own or use them to
train AI. Full terms: [soundza.com/license](https://soundza.com/license).
