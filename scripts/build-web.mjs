// Turns src/index.html into the two shipped copies: www/ (inside the app) and docs/ (the website).
// Fonts, three.js and icons are bundled, so the game loads nothing from other servers.
import { readFileSync, writeFileSync, cpSync, mkdirSync } from "node:fs";
import { fileURLToPath } from "node:url";
import { join, dirname } from "node:path";
const root = join(dirname(fileURLToPath(import.meta.url)), ".."), at = (...p) => join(root, ...p);
const SITE = "https://last-saga.github.io/misguider/";
const one = (s, a, b) => { if (s.split(a).length !== 2) throw new Error("expected exactly one: " + a); return s.replace(a, () => b); };
let s = readFileSync(at("src/index.html"), "utf8");
s = one(s, s.match(/<link rel="stylesheet" href="https:\/\/fonts\.googleapis\.com[^>]*>/)[0], '<link rel="stylesheet" href="fonts/fonts.css">');
s = one(s, "https://cdnjs.cloudflare.com/ajax/libs/three.js/r128/three.min.js", "three.min.js");
s = one(s, '<meta name="viewport"', `<script>window.MG_LOCAL=1;window.MG_SITE=${JSON.stringify(SITE)}</script>\n<meta name="viewport"`);
s = one(s, "window.followMe={", "0&&{"); // the test handle stays out of released copies
s = s.replace(/<meta name="claude:search"[^>]*>\n?/, "");
const web = one(s, "</title>", `</title>
<meta name="description" content="Lead a line of tourists across four cities. Mind the traffic, catch the bus.">
<link rel="canonical" href="${SITE}">
<meta property="og:type" content="website"><meta property="og:url" content="${SITE}"><meta property="og:title" content="MisGuider: Tourist Chaos">
<meta property="og:description" content="Gather the tourists, cross the city, catch the bus. How long can your line get?">
<meta property="og:image" content="${SITE}og.jpg"><meta property="og:image:width" content="1200"><meta property="og:image:height" content="630"><meta name="twitter:card" content="summary_large_image">
<link rel="icon" href="icons/icon-192.png"><link rel="apple-touch-icon" href="icons/icon-180.png"><link rel="manifest" href="manifest.webmanifest">`);
for (const [dir, html] of [["www", s], ["docs", web]]) {
  mkdirSync(at(dir, "icons"), { recursive: true });
  writeFileSync(at(dir, "index.html"), html);
  cpSync(at("assets/fonts"), at(dir, "fonts"), { recursive: true });
  cpSync(at("assets/three.min.js"), at(dir, "three.min.js"));
  cpSync(at("assets/icons"), at(dir, "icons"), { recursive: true });
}
const ext = [...s.matchAll(/(?:src|href)=["'`](https?:[^"'`]+)/g)].map(m => m[1]).filter(u => !u.includes("${"));
if (ext.length) throw new Error("external files in the app build: " + ext.join(", "));
console.log("www/ and docs/ built");
