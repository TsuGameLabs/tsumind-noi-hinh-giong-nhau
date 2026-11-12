export default class EffectManager {
  constructor (canvas, container, tileSize, rows, cols) {
    this.canvas = canvas
    this.ctx = this.canvas.getContext('2d')
    this.container = container
    // internal state for live updates
    this._rafId = null
    this._dpr = window.devicePixelRatio || 1
    this._boundWindowChange = this._handleWindowChange.bind(this)
    this._resizeObserver = null
    this._listenersRegistered = false
    this.setSize(tileSize, rows, cols)
  }

  setSize (tileSize, rows, cols) {
    this.tileSize = tileSize; this.rows = rows; this.cols = cols
    // base margin (one tile) so path coordinates (padded indexes) map correctly
    const baseMargin = Math.round(tileSize)
    // extra visual padding so strokes and shadow blur are not clipped
    // add a small bonus so strokes/shadows always fit inside the buffer (+8..+16px)
    const EXTRA_PAD_BONUS = 12
    const basePad = Math.max(12, Math.floor(tileSize * 0.12))
    const extraPad = Math.ceil(basePad + EXTRA_PAD_BONUS)
    this._pad = extraPad // used later for endpoint offsets
    this._margin = baseMargin + extraPad
    // keep a small margin around the visible board so the line can extend outside tiles
    const cssW = cols * tileSize + this._margin * 2
    const cssH = rows * tileSize + this._margin * 2
    const dpr = window.devicePixelRatio || 1
    this.canvas.width = Math.round(cssW * dpr)
    this.canvas.height = Math.round(cssH * dpr)
    // position canvas so it exactly covers the board plus margin padding
    // compute board position relative to canvas parent (board-wrapper)
    this.canvas.style.transform = 'none'
    // ensure canvas sits above the board but below modal overlays
    this.canvas.style.zIndex = '50'
    this.canvas.style.width = `${cssW}px`
    this.canvas.style.height = `${cssH}px`
    // reparent canvas directly under document.body and use fixed positioning
    try {
      if (this.canvas.parentElement !== document.body) {
        document.body.appendChild(this.canvas)
      }
      this.canvas.style.position = 'fixed'
      // make sure it doesn't capture pointer events
      this.canvas.style.pointerEvents = 'none'
    } catch (e) { /* ignore in restricted env */ }
    // set drawing transform for devicePixelRatio scaling
    this.ctx.setTransform(dpr, 0, 0, dpr, 0, 0)
    this.ctx.lineJoin = 'round'
    this.ctx.lineCap = 'round'
    // compute and set absolute position later (use updatePosition)
    this.clear()
    if (typeof this.updatePosition === 'function') this.updatePosition()
    // ensure we observe layout/viewport changes so canvas stays in sync
    this._dpr = dpr
    this._registerListeners()
  }

  _handleWindowChange () {
    // Debounce via requestAnimationFrame for smooth updates
    try {
      if (this._rafId) cancelAnimationFrame(this._rafId)
      this._rafId = requestAnimationFrame(() => {
        this._rafId = null
        try {
          const curDpr = window.devicePixelRatio || 1
          if (curDpr !== this._dpr) {
            // devicePixelRatio changed (zoom or display change) - resize canvas buffer
            this._dpr = curDpr
            // re-create pixel buffer and restore transforms/position
            this.setSize(this.tileSize, this.rows, this.cols)
            return
          }
        } catch (e) {}
        try { this.updatePosition() } catch (e) {}
      })
    } catch (e) {}
  }

  _registerListeners () {
    if (this._listenersRegistered) return
    try {
      window.addEventListener('resize', this._boundWindowChange, { passive: true })
      window.addEventListener('scroll', this._boundWindowChange, { passive: true })
      // observe container size/position changes (layout updates)
      if (typeof ResizeObserver !== 'undefined') {
        try {
          this._resizeObserver = new ResizeObserver(() => this._handleWindowChange())
          if (this.container && typeof this.container === 'object') this._resizeObserver.observe(this.container)
        } catch (e) {}
      }
      this._listenersRegistered = true
    } catch (e) {}
  }

  _unregisterListeners () {
    if (!this._listenersRegistered) return
    try { window.removeEventListener('resize', this._boundWindowChange) } catch (e) {}
    try { window.removeEventListener('scroll', this._boundWindowChange) } catch (e) {}
    try { if (this._resizeObserver) { this._resizeObserver.disconnect(); this._resizeObserver = null } } catch (e) {}
    try { if (this._rafId) cancelAnimationFrame(this._rafId) } catch (e) {}
    this._rafId = null; this._listenersRegistered = false
  }

  stop () {
    // stop observing and release references (called by app on teardown)
    try { this._unregisterListeners() } catch (e) {}
  }

  updatePosition () {
    try {
      // position canvas relative to viewport (fixed) so drawing uses global page coords
      const boardRect = this.container.getBoundingClientRect()
      const left = Math.round(boardRect.left - this._margin)
      const top = Math.round(boardRect.top - this._margin)
      this.canvas.style.left = `${left}px`
      this.canvas.style.top = `${top}px`
    } catch (e) { /* ignore if DOM not ready */ }
  }

  clear () {
    // reset transform, clear full device-pixel buffer, then restore transform
    this.ctx.save()
    this.ctx.setTransform(1, 0, 0, 1, 0, 0)
    this.ctx.clearRect(0, 0, this.canvas.width, this.canvas.height)
    this.ctx.restore()
  }

  drawPath (path, color = 'rgba(255,220,100,0.95)') {
    if (!path || path.length < 2) return
    const ctx = this.ctx; ctx.save(); this.clear()
    // subtler thinner line
    ctx.strokeStyle = color
    ctx.lineWidth = Math.max(2, Math.round(this.tileSize * 0.06))
    ctx.shadowColor = 'rgba(0,0,0,0.06)'
    ctx.shadowBlur = Math.max(1, Math.round(this.tileSize * 0.035))

    // convert grid padded coordinates to pixel centers. padded coord 1 -> first tile.
    const pts = path.map(p => { const r = p[0]; const c = p[1]; return { x: this._margin + (c - 0.5) * this.tileSize, y: this._margin + (r - 0.5) * this.tileSize } })

    // extra pad so endpoints are outside the tile edge but still inside canvas
    const pad = (typeof this._pad === 'number') ? this._pad : Math.max(12, Math.floor(this.tileSize * 0.12))

    // compute start offset toward next point
    const sd = { x: pts[1].x - pts[0].x, y: pts[1].y - pts[0].y }
    const Ls = Math.hypot(sd.x, sd.y) || 1
    const sUx = sd.x / Ls; const sUy = sd.y / Ls
    const start = { x: pts[0].x + sUx * (this.tileSize * 0.5 + pad), y: pts[0].y + sUy * (this.tileSize * 0.5 + pad) }

    // compute end offset using direction from prev to last, step outward
    const last = pts[pts.length - 1]
    const prev = pts[pts.length - 2]
    const ed = { x: last.x - prev.x, y: last.y - prev.y }
    const Le = Math.hypot(ed.x, ed.y) || 1
    const eUx = ed.x / Le; const eUy = ed.y / Le
    const end = { x: last.x - eUx * (this.tileSize * 0.5 + pad), y: last.y - eUy * (this.tileSize * 0.5 + pad) }

    // draw straight segmented polyline
    ctx.beginPath()
    ctx.moveTo(start.x, start.y)
    if (pts.length === 2) {
      ctx.lineTo(end.x, end.y)
    } else {
      for (let i = 1; i < pts.length - 1; i++) {
        ctx.lineTo(pts[i].x, pts[i].y)
      }
      ctx.lineTo(end.x, end.y)
    }
    ctx.stroke()
    ctx.restore()
  }

  show (path, ms = 400) {
    this.drawPath(path)
    return new Promise(resolve => setTimeout(() => { this.clear(); resolve() }, ms))
  }
}
