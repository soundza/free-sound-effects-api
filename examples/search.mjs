// Search soundza (https://soundza.com) for free sound effects, and download the
// first result if SOUNDZA_API_KEY is set. Node 18+, no dependencies.
// Usage: node examples/search.mjs "coin pickup" [output-folder]
// Docs: https://soundza.com/developers
import { writeFile, mkdir } from "node:fs/promises";
import { join } from "node:path";

const API = "https://api.soundza.com/v1";
const query = process.argv[2] ?? "coin pickup";
const outDir = process.argv[3] ?? ".";
const key = process.env.SOUNDZA_API_KEY;

// Search: no key needed (up to 3 pages of 20 results without one).
const params = new URLSearchParams({ q: query, type: "sound_effect", per_page: "5" });
const res = await fetch(`${API}/sounds/search?${params}`);
if (!res.ok) throw new Error(`Search failed: ${res.status} ${await res.text()}`);
const { sounds } = await res.json();
if (sounds.length === 0) throw new Error(`No sounds for "${query}"`);

for (const s of sounds) console.log(`${s.id}  ${s.title}  (${s.duration}s)  ${s.url}`);

// Download: needs a free key from https://soundza.com/developers/keys.
// Keep the key on your server or build machine, never in a browser game.
if (key) {
  const sound = sounds[0];
  // /file answers with a redirect to a short-lived link. Read it ourselves so
  // the Authorization header isn't sent on to the storage host.
  const file = await fetch(`${API}/sounds/${sound.id}/file`, {
    headers: { Authorization: `Bearer ${key}` },
    redirect: "manual",
  });
  const location = file.headers.get("location");
  if (!location) throw new Error(`Download failed: ${file.status} ${await file.text()}`);
  const audio = await fetch(location);
  await mkdir(outDir, { recursive: true });
  const path = join(outDir, `${sound.url.split("/").pop()}.${sound.file_extension ?? "wav"}`);
  await writeFile(path, Buffer.from(await audio.arrayBuffer()));
  console.log(`Saved ${path}`);
}
