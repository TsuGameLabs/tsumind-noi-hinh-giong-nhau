// Mini embedding wrapper for 'Nối Hình Giống Nhau' game
// Provides a tiny, platform-agnostic API: mount(container, options) -> instance

export async function mount (container, options = {}) {
  // dynamic import to avoid double-loading when included directly in index.html
  try {
    const game = await import('../app.js')
    const mountOpts = Object.assign({}, options, { container })
    if (game && typeof game.initGame === 'function') {
      await game.initGame(mountOpts)
      return {
        destroy: async () => { try { if (typeof game.destroyGame === 'function') await game.destroyGame() } catch (e) {} },
        api: () => (typeof game.getGameAPI === 'function' ? game.getGameAPI() : {})
      }
    } else {
      console.warn('mini-engine: game module loaded but does not export initGame')
    }
  } catch (err) {
    console.warn('mini-engine: failed to load game module (continuing with stub):', err && (err.message || err))
  }

  // Return a safe stub so callers can continue without throwing/unhandled rejection
  return {
    destroy: async () => {},
    api: () => ({})
  }
}

export default { mount }
