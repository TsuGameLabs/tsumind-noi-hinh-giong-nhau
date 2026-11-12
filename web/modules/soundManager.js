export default class SoundManager {
  constructor () {
    try { this.ctx = new (window.AudioContext || window.webkitAudioContext)() } catch (e) { this.ctx = null }
    this.muted = false
  }

  toggleMute () { this.muted = !this.muted }
  _playTone (freq = 440, duration = 0.08, type = 'sine', gain = 0.12) {
    if (this.muted || !this.ctx) return
    const ctx = this.ctx
    const o = ctx.createOscillator()
    const g = ctx.createGain()
    o.type = type; o.frequency.value = freq
    g.gain.value = gain
    o.connect(g); g.connect(ctx.destination)
    o.start()
    const t = ctx.currentTime + duration
    g.gain.exponentialRampToValueAtTime(0.0001, t)
    o.stop(t + 0.02)
  }

  playSelect () { this._playTone(880, 0.06, 'sine', 0.08) }
  playMatch () { this._playTone(560, 0.10, 'sine', 0.12); setTimeout(() => this._playTone(720, 0.08, 'sine', 0.09), 80) }
  playWrong () { this._playTone(200, 0.12, 'sawtooth', 0.08) }
  playShuffle () { this._playTone(420, 0.06, 'triangle', 0.07); setTimeout(() => this._playTone(520, 0.06, 'triangle', 0.07), 60) }
  playComplete () {
    this._playTone(720, 0.08, 'sine', 0.12)
    setTimeout(() => this._playTone(880, 0.10, 'sine', 0.14), 100)
    setTimeout(() => this._playTone(640, 0.12, 'sine', 0.12), 230)
  }
}
