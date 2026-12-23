# MisGuider: Tourist Chaos

Lead a growing line of tourists across Istanbul, Venice, Tokyo and Cairo. HTML5 game (three.js) in a Capacitor 8 app.

- `src/index.html`: the game, the only file to edit
- `npm run build`: writes `www/` (inside the app) and `docs/` (website, GitHub Pages) from `src/` and `assets/`
- `scripts/subset-fonts.py`: run after changing texts, so new letters are in the bundled fonts
- `docs/privacy.html`, `docs/support.html`: policy and support page
- `ios/`: Xcode project (CocoaPods), built on Codemagic. `codemagic.yaml`: `ios-release` sends the build to TestFlight, `store-metadata` uploads the store page from `fastlane/`
- The Android workflow needs `npx cap add android` first
