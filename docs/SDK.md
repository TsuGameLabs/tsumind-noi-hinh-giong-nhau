Mini SDK wrapper for 'Nối Hình Giống Nhau'
----------------------------------------

This small SDK wrapper exposes a simple API to mount the game into a host container and control it.

Usage (browser):

1. Include the game files and the SDK wrapper in your page.

2. Mount the game into a container element:

```html
<div id="game-host"></div>
<script type="module">
  import { mount } from './sdk/mini-engine.js';
  (async ()=>{
    const inst = await mount(document.getElementById('game-host'));
    // inst.api() returns an object with helper methods: saveScore, startLevel, getState, renderLeaderboard, stop
  })();
</script>
```

Notes:
- The wrapper uses the existing `initGame` exported by `app.js` and provides `destroy` and `api` accessors.
- This SDK is intentionally lightweight and meant for embedding the game in other pages or projects.
