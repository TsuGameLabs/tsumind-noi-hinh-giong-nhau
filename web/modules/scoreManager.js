export default class ScoreManager {
  constructor ({ timeLimit = 90, basePoints = 100, onTick = null } = {}) {
    this.timeLimit = timeLimit
    this.basePoints = basePoints
    this.onTick = onTick || function () {}
    this.score = 0
    this.flips = 0
    this.combo = 0
    this.comboExpiry = 1200 // ms
    this._comboTimer = null
    this._running = false
    this._startTs = 0
    this._timeLeft = timeLimit
    this._raf = null
  }

  start () { this._running = true; this._startTs = performance.now(); this._timeLeft = this.timeLimit; this._tick() }
  stop () { this._running = false; if (this._raf) cancelAnimationFrame(this._raf); this._raf = null; clearTimeout(this._comboTimer) }
  isRunning () { return !!this._running }
  getDuration () { return Math.max(0, Math.round((this.timeLimit - this._timeLeft) * 1000)) }
  _tick () {
    if (!this._running) return
    const now = performance.now()
    const elapsed = (now - this._startTs) / 1000
    this._timeLeft = Math.max(0, this.timeLimit - elapsed)
    this.onTick({ timeLeft: this._timeLeft, score: this.score, combo: this.combo })
    if (this._timeLeft <= 0) { this._running = false; return }
    this._raf = requestAnimationFrame(() => this._tick())
  }

  addMatch () {
    // combo increases when matches within comboExpiry
    if (this._comboTimer) { this.combo++; clearTimeout(this._comboTimer) } else this.combo = 1
    this._comboTimer = setTimeout(() => { this.combo = 0; this._comboTimer = null; this.onTick({ timeLeft: this._timeLeft, score: this.score, combo: this.combo }) }, this.comboExpiry)
    // improved scoring formula:
    // - combo yields a multiplicative bonus (capped)
    // - time remaining increases multiplier (encourages speed)
    // - apply diminishing returns for very large combos
    const timeFactor = (this.timeLimit > 0) ? (this._timeLeft / this.timeLimit) : 0
    const comboCap = 12
    const comboLevel = Math.min(Math.max(0, this.combo - 1), comboCap)
    const comboMultiplier = 1 + comboLevel * 0.25 // each extra combo +25%
    const timeMultiplier = 1 + timeFactor * 0.6 // up to +60%
    const raw = this.basePoints * comboMultiplier * timeMultiplier
    const points = Math.max(1, Math.round(raw))
    this.score += points
    this.onTick({ timeLeft: this._timeLeft, score: this.score, combo: this.combo })
    return { points, combo: this.combo, total: this.score }
  }

  getState () { return { score: this.score, combo: this.combo, timeLeft: this._timeLeft, timeLimit: this.timeLimit, flips: this.flips || 0 } }
  restoreState (state) {
    if (!state) return
    try {
      this.score = Number(state.score) || 0
      this.combo = Number(state.combo) || 0
      this._timeLeft = (typeof state.timeLeft === 'number') ? state.timeLeft : (this.timeLimit || 0)
      this.flips = Number(state.flips) || 0
      // ensure tick callback reflects restored values
      try { this.onTick({ timeLeft: this._timeLeft, score: this.score, combo: this.combo }) } catch (e) {}
    } catch (e) {}
  }

  async saveScore (name, levelId) {
    const duration = Math.max(0, Math.round((this.timeLimit - this._timeLeft) * 1000))
    const payload = { levelId, name: name || 'Player', score: this.score, flips: this.flips || 0, ts: Date.now(), duration }
    try {
      const key = `noi-hinh-hs-${levelId}`
      const rawLocal = localStorage.getItem(key); const arr = rawLocal ? JSON.parse(rawLocal) : []
      arr.push(payload)
      arr.sort((a, b) => { if ((a.flips || 0) !== (b.flips || 0)) return (a.flips || 0) - (b.flips || 0); return (b.score || 0) - (a.score || 0) })
      localStorage.setItem(key, JSON.stringify(arr.slice(0, 50)))
      return false
    } catch (e) { return false }
  }
}
