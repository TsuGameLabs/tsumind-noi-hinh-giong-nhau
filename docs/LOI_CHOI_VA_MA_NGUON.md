Local UI entry: `web/app.js`. To preview the modular/agnostic game UI open `index.html` which loads `app.js`.

Added files (local to this implementation):
- `app.js` - game UI entry (ES module)
- `modules/` - `gridManager.js`, `matchEngine.js`, `effectManager.js`, `solver.js`
- `assets/` - placeholder SVG sprite `tileset.svg` and UI assets
- `styles.css` - styles for responsive grid and effects

Notes:
- Assets are placeholders (SVG); replace with final sprite sheet when ready.
- The Match Engine implements a directional BFS that limits turns to <= 2 (0/1/2 segments rules).
