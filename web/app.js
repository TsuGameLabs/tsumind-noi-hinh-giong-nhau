import GridManager from './modules/gridManager.js'
import { findPath } from './modules/matchEngine.js'
import EffectManager from './modules/effectManager.js'
import { findAnyMatch } from './modules/solver.js'
import SoundManager from './modules/soundManager.js'
import ScoreManager from './modules/scoreManager.js'

// Gốc tài nguyên = thư mục chứa app.js, không phụ thuộc URL của trang đang mở.
const GOC = new URL('./', import.meta.url).href

let levels = []
let currentLevelIndex = 0
let gridManager = null
let effectManager = null
const sound = new SoundManager()
let scoreMgr = null
// public SDK API holder (populated in initGame)
let __noi_game_api = {}

let tileSize = 64
let selected = null
let inputLocked = false
let theme = 'abstract'
// additional UI refs
let pauseBtn = null; let settingsBtn = null; let settingsModal = null; let chkDefault = null; let settingsCloseBtn = null
let leaderboardBtn = null; let leaderboardModal = null; let leaderboardCloseBtn = null
let gamemodeBtn = null; let gamemodeModal = null; let gamemodeCloseBtn = null; let gamemodeRadios = null
let themeRadios = null; let themeSelect = null
let gameMode = 'hold' // 'hold' | 'auto-drop' | 'shuffle'

// save/resume UI refs
let saveGameBtn = null; let saveGameModal = null; let saveGameNameInput = null; let saveGameConfirm = null; let saveGameCancel = null
let resumeModal = null; let resumeMsg = null; let resumeContinueBtn = null; let resumeDiscardBtn = null; let resumeDeleteBtn = null
let savedRecordsBtn = null; let autosavePrompt = null; let autosaveContinueBtn = null; let autosaveRestartBtn = null; let autosaveCloseBtn = null

// UI refs (may be created dynamically if SDK container used)
let boardEl = null; let overlay = null; let hintBtn = null; let shuffleBtn = null

async function ensureUI (container) {
  // prefer existing DOM if present
  const root = document.getElementById('game-root') || container || document.body
  boardEl = document.getElementById('board') || root.querySelector('#board')
  overlay = document.getElementById('overlay') || root.querySelector('#overlay')
  hintBtn = document.getElementById('btn-hint') || root.querySelector('#btn-hint')
  shuffleBtn = document.getElementById('btn-shuffle') || root.querySelector('#btn-shuffle')
  themeRadios = root.querySelectorAll('input[name="theme"]')
  themeSelect = document.getElementById('noi-theme-select') || root.querySelector('#noi-theme-select')
  // save/resume UI
  saveGameBtn = document.getElementById('btn-save-game')
  saveGameModal = document.getElementById('save-game-modal')
  saveGameNameInput = document.getElementById('save-game-name')
  saveGameConfirm = document.getElementById('btn-save-game-confirm')
  saveGameCancel = document.getElementById('btn-save-game-cancel')
  resumeModal = document.getElementById('resume-modal')
  resumeMsg = document.getElementById('resume-msg')
  resumeContinueBtn = document.getElementById('btn-resume-continue')
  resumeDiscardBtn = document.getElementById('btn-resume-discard')
  resumeDeleteBtn = document.getElementById('btn-resume-delete')
  // saved records / autosave prompt
  savedRecordsBtn = document.getElementById('btn-saved-records') || root.querySelector('#btn-saved-records')
  autosavePrompt = document.getElementById('autosave-prompt')
  autosaveContinueBtn = document.getElementById('btn-autosave-continue')
  autosaveRestartBtn = document.getElementById('btn-autosave-restart')
  autosaveCloseBtn = document.getElementById('btn-autosave-close')
  // optional controls
  pauseBtn = document.getElementById('btn-pause') || root.querySelector('#btn-pause')
  settingsBtn = document.getElementById('btn-settings') || root.querySelector('#btn-settings')
  settingsModal = document.getElementById('settings-modal') || root.querySelector('#settings-modal')
  chkDefault = document.getElementById('chk-default')
  settingsCloseBtn = document.getElementById('btn-settings-close')
  leaderboardBtn = document.getElementById('btn-leaderboard')
  leaderboardModal = document.getElementById('leaderboard-modal')
  leaderboardCloseBtn = document.getElementById('btn-leaderboard-close')
  // game mode controls
  gamemodeBtn = document.getElementById('btn-game-mode') || root.querySelector('#btn-game-mode')
  gamemodeModal = document.getElementById('gamemode-modal') || root.querySelector('#gamemode-modal')
  gamemodeCloseBtn = document.getElementById('btn-gamemode-close')
  gamemodeRadios = root.querySelectorAll('input[name="gamemode"]')
  if (!boardEl || !overlay) {
    // build minimal UI inside root
    const html = `
      <div id="hud">
        <div class="controls"><button id="btn-hint" class="btn">Gợi ý</button><button id="btn-shuffle" class="btn">Đổi vị trí</button></div>
        <div class="status"><div id="score">Điểm: <span id="score-value">0</span></div><div id="combo">Combo: <span id="combo-value">1x</span></div><div id="info">Level <span id="level">1</span></div></div>
        <div id="timer" role="progressbar"><div id="progress"></div></div>
      </div>
      <div id="board-wrapper"><div id="board"></div><canvas id="overlay"></canvas></div>
      <div id="level-complete" class="overlay hidden"><div class="modal"><h2>Hoàn thành Level <span id="lc-level">1</span></h2><p>Điểm của bạn: <strong id="lc-score">0</strong></p><div class="modal-actions"><button id="btn-save-score" class="btn">Lưu điểm</button><button id="btn-next-level" class="btn">Level tiếp theo</button><button id="btn-replay" class="btn">Chơi lại</button></div></div></div>`
    const wrapper = document.createElement('div'); wrapper.id = 'game-root'; wrapper.innerHTML = html; root.appendChild(wrapper)
    boardEl = document.getElementById('board'); overlay = document.getElementById('overlay'); hintBtn = document.getElementById('btn-hint'); shuffleBtn = document.getElementById('btn-shuffle')
    themeSelect = document.getElementById('noi-theme-select')
    // wire newly created optional elements
    pauseBtn = document.getElementById('btn-pause')
    settingsBtn = document.getElementById('btn-settings')
    settingsModal = document.getElementById('settings-modal')
    chkDefault = document.getElementById('chk-default')
    settingsCloseBtn = document.getElementById('btn-settings-close')
    leaderboardBtn = document.getElementById('btn-leaderboard')
    leaderboardModal = document.getElementById('leaderboard-modal')
    leaderboardCloseBtn = document.getElementById('btn-leaderboard-close')
    // game mode
    document.getElementById('btn-game-mode') && (document.getElementById('btn-game-mode').dataset.ready = '1')
  }
}

// small helper: show transient toast notification
function showNotification (msg, ms = 2000) {
  const wrapId = 'toast-wrap'
  let wrap = document.getElementById(wrapId)
  if (!wrap) { wrap = document.createElement('div'); wrap.id = wrapId; wrap.className = 'toast-wrap'; document.body.appendChild(wrap) }
  const t = document.createElement('div'); t.className = 'toast'; t.textContent = msg; wrap.appendChild(t)
  setTimeout(() => { t.style.transition = 'opacity 260ms ease'; t.style.opacity = '0'; setTimeout(() => t.remove(), 260) }, ms)
}

async function loadLevels () {
  try {
    const r = await fetch(GOC + 'levels.json')
    if (r.ok) levels = await r.json()
  } catch (e) { /* ignore */ }
  if (!levels || !levels.length) levels = [{ id: 'default', rows: 6, cols: 8, types: 12, gravity: 'down', timeLimit: 90, basePoints: 100 }]
}

function calculateTileSize (rows, cols) {
  // Compute tile size so the board fits the viewport and touches screen edges.
  const hud = document.getElementById('hud')
  const hudH = hud ? Math.ceil(hud.getBoundingClientRect().height) : 80
  const minW = 320; const minH = 240
  // measure the actual board container wrapper so sizing matches layout
  const wrapper = document.getElementById('board-wrapper')
  const wrect = wrapper ? wrapper.getBoundingClientRect() : null
  const availW = Math.max(minW, wrect ? wrect.width : window.innerWidth)
  // use wrapper height if available (it is flex-grown to fill remaining viewport)
  const availH = Math.max(minH, wrect ? wrect.height : Math.max(window.innerHeight - hudH - 8, minH))

  let tile = Math.floor(Math.min(availW / cols, availH / rows))

  // enforce reasonable bounds but allow the board to scale fully
  const maxTile = window.innerWidth >= 1600 ? 220 : 160
  const minTile = 24 // allow smaller tiles on constrained screens so board fits
  tile = Math.max(minTile, Math.min(tile, maxTile))
  return tile
}

function setupEffectManager (rows, cols) {
  tileSize = calculateTileSize(rows, cols)
  if (!effectManager) effectManager = new EffectManager(overlay, boardEl, tileSize, rows, cols)
  else effectManager.setSize(tileSize, rows, cols)
}

function renderBoard (rows, cols) {
  // set layout sizes first to avoid layout jitter
  boardEl.style.gridTemplateColumns = `repeat(${cols}, ${tileSize}px)`
  boardEl.style.gridAutoRows = `${tileSize}px`
  boardEl.style.width = `${cols * tileSize}px`
  boardEl.style.height = `${rows * tileSize}px`
  const b = gridManager.getPaddedBoard()
  const frag = document.createDocumentFragment()
  for (let r = 1; r <= rows; r++) {
    for (let c = 1; c <= cols; c++) {
      const val = b[r][c]
      const el = document.createElement('div')
      el.className = 'tile' + (val === 0 ? ' empty' : '')
      el.dataset.r = String(r - 1)
      el.dataset.c = String(c - 1)
      el.style.width = `${tileSize}px`
      el.style.height = `${tileSize}px`
      if (val !== 0) {
        if (theme === 'numbers') {
          // use image assets for numeric tiles (02.svg etc). pad to two digits
          const idx = String(val).padStart(2, '0')
          el.innerHTML = `<img class="tile-number-img" src="${GOC}assets/numbers/${idx}.svg" alt="${val}" />`
        } else {
          // use 'animal' set for animals, 'abstract' for the abstract theme
          const idPrefix = (theme === 'animals') ? 'animal' : 'abstract'
          el.innerHTML = `<svg class="icon" viewBox="0 0 64 64" preserveAspectRatio="xMidYMid meet"><use href="${GOC}assets/tileset.svg#${idPrefix}-${val}"></use></svg>`
        }
      }
      el.addEventListener('click', onTileClick)
      frag.appendChild(el)
    }
  }
  // replace children atomically with the fragment to reduce flicker
  try { boardEl.replaceChildren(frag) } catch (e) { boardEl.innerHTML = ''; boardEl.appendChild(frag) }
  // ensure overlay canvas is positioned to match freshly-rendered board
  try { if (effectManager && typeof effectManager.updatePosition === 'function') effectManager.updatePosition() } catch (e) {}
}

function deselect () { if (selected && selected.el) selected.el.classList.remove('selected'); selected = null }

// Wait for CSS transition (opacity/transform) to finish on an element
function waitForTransition (el, timeout = 420) {
  return new Promise(resolve => {
    if (!el) return resolve()
    let done = false
    const handler = (e) => {
      if (e && e.propertyName && (e.propertyName === 'opacity' || e.propertyName === 'transform')) {
        if (!done) { done = true; el.removeEventListener('transitionend', handler); resolve() }
      }
    }
    el.addEventListener('transitionend', handler)
    // fallback in case transitionend doesn't fire
    setTimeout(() => { if (!done) { done = true; try { el.removeEventListener('transitionend', handler) } catch (e) {} resolve() } }, timeout + 80)
  })
}

async function onTileClick (e) {
  if (inputLocked) return
  const el = e.currentTarget
  const r = Number(el.dataset.r)
  const c = Number(el.dataset.c)
  const pad = gridManager.getPaddedBoard()
  const val = pad[r + 1][c + 1]
  if (val === 0) return
  // start timer on first real interaction (player clicked a non-empty tile)
  try { if (scoreMgr && !scoreMgr.isRunning()) { scoreMgr.start(); if (pauseBtn) { pauseBtn.dataset.paused = '0'; pauseBtn.textContent = 'Tạm dừng' } } } catch (e) {}
  sound.playSelect()
  if (selected && selected.r === r && selected.c === c) { deselect(); return }
  if (!selected) {
    selected = { r, c, el }
    el.classList.add('selected')
    // count flip for leaderboard (fewest flips is better)
    if (scoreMgr) { scoreMgr.flips = (scoreMgr.flips || 0) + 1; const fc = document.getElementById('flip-count'); if (fc) fc.textContent = scoreMgr.flips }
    return
  }

  // second selection
  const a = selected; const b = { r, c, el }
  const padBoard = gridManager.getPaddedBoard()
  const va = padBoard[a.r + 1][a.c + 1]
  const vb = padBoard[b.r + 1][b.c + 1]
  if (va !== vb) { // wrong
    a.el.classList.remove('selected'); b.el.classList.add('selected')
    sound.playWrong()
    setTimeout(() => { b.el.classList.remove('selected'); selected = null }, 260)
    return
  }

  inputLocked = true
  const path = findPath(padBoard, a.r + 1, a.c + 1, b.r + 1, b.c + 1)
  if (!path) { a.el.classList.remove('selected'); b.el.classList.add('wrong'); sound.playWrong(); setTimeout(() => { b.el.classList.remove('wrong'); selected = null; inputLocked = false }, 280); return }

  await effectManager.show(path, 420)
  // trigger visual removal animation
  a.el.classList.add('removed'); b.el.classList.add('removed')
  // scoring
  const matchInfo = scoreMgr.addMatch()
  document.getElementById('score-value').textContent = scoreMgr.score
  document.getElementById('combo-value').textContent = (scoreMgr.combo > 0 ? scoreMgr.combo + 'x' : '1x')
  sound.playMatch()

  // wait for CSS transition to finish so animation completes before DOM updates
  await Promise.all([waitForTransition(a.el), waitForTransition(b.el)])

  // update logical board
  gridManager.removePair(a.r, a.c, b.r, b.c)

  if (gameMode === 'hold') {
    // only update the two tile elements to avoid re-creating entire board
    try { a.el.classList.remove('removed', 'selected'); a.el.classList.add('empty'); a.el.innerHTML = '' } catch (e) {}
    try { b.el.classList.remove('removed', 'selected'); b.el.classList.add('empty'); b.el.innerHTML = '' } catch (e) {}
  } else {
    // apply behavior then re-render board atomically
    if (gameMode === 'auto-drop') {
      gridManager.applyGravity(gridManager.config.gravity || 'down')
    } else if (gameMode === 'shuffle') {
      gridManager.shuffleInPlace()
    }
    renderBoard(gridManager.rows, gridManager.cols)
  }
  inputLocked = false; selected = null

  // check completion
  const remaining = countRemaining(gridManager.getPaddedBoard(), gridManager.rows, gridManager.cols)
  if (remaining === 0) { levelComplete(); return }

  autoSave()

  // ensure at least one possible move remains; if not shuffle
  if (!findAnyMatch(gridManager.getPaddedBoard(), gridManager.rows, gridManager.cols)) {
    gridManager.shuffleInPlace()
    let tries = 0
    while (!findAnyMatch(gridManager.getPaddedBoard(), gridManager.rows, gridManager.cols) && tries < 200) { gridManager.swapRandom(); tries++ }
    renderBoard(gridManager.rows, gridManager.cols)
  }
}

function countRemaining (board, rows, cols) { let c = 0; for (let r = 1; r <= rows; r++) for (let col = 1; col <= cols; col++) if (board[r][col] !== 0) c++; return c }

function showOverlay (show, levelId, score) {
  const ov = document.getElementById('level-complete'); if (!ov) return
  if (show) {
    document.getElementById('lc-level').textContent = String(currentLevelIndex + 1)
    document.getElementById('lc-score').textContent = score || 0
    const nextBtn = document.getElementById('btn-next-level')
    if (nextBtn) {
      if (currentLevelIndex < levels.length - 1) {
        nextBtn.style.display = ''
        nextBtn.textContent = `Level ${currentLevelIndex + 2}`
      } else {
        nextBtn.style.display = 'none'
      }
    }
    ov.classList.remove('hidden')
  } else ov.classList.add('hidden')
}

function levelComplete () {
  inputLocked = true; scoreMgr.stop(); sound.playComplete(); try { localStorage.removeItem('noi-autosave') } catch (e) {}; showOverlay(true, levels[currentLevelIndex].id, scoreMgr.score)
}

function applySavedGame (s) {
  try {
    if (!s) return
    currentLevelIndex = typeof s.levelIndex === 'number' ? s.levelIndex : 0
    const lvl = levels[currentLevelIndex] || { rows: s.rows || 6, cols: s.cols || 8, types: s.types || 12, gravity: 'down', timeLimit: (s.scoreState && s.scoreState.timeLimit) || 90, basePoints: 100 }
    document.getElementById('level').textContent = currentLevelIndex + 1
    const levelNameEl = document.getElementById('noi-level-name')
    const levelGridEl = document.getElementById('noi-level-grid')
    if (levelNameEl) levelNameEl.textContent = lvl.name || 'Level'
    if (levelGridEl) levelGridEl.textContent = `${s.rows || lvl.rows}x${s.cols || lvl.cols}`
    const settingsLevelLabel = document.getElementById('settings-level-label')
    if (settingsLevelLabel) settingsLevelLabel.textContent = String(currentLevelIndex + 1)
    gridManager = new GridManager(s.rows || lvl.rows, s.cols || lvl.cols, s.types || lvl.types, { gravity: lvl.gravity || 'down' })
    // accept padded board if provided
    if (s.board) gridManager.board = s.board
    setupEffectManager(gridManager.rows, gridManager.cols)
    if (scoreMgr) scoreMgr.stop()
    scoreMgr = new ScoreManager({ timeLimit: (s.scoreState && s.scoreState.timeLimit) || lvl.timeLimit, basePoints: lvl.basePoints, onTick: onScoreTick })
    if (scoreMgr.restoreState && s.scoreState) scoreMgr.restoreState(s.scoreState)
    scoreMgr.flips = s.flips || (s.scoreState && s.scoreState.flips) || 0
    document.getElementById('score-value').textContent = scoreMgr.score
    document.getElementById('combo-value').textContent = (scoreMgr.combo > 0 ? scoreMgr.combo + 'x' : '1x')
    const fc = document.getElementById('flip-count'); if (fc) fc.textContent = scoreMgr.flips
    gameMode = s.gameMode || gameMode
    theme = s.theme || lvl.theme || theme
    if (themeRadios) themeRadios.forEach(r => r.checked = (r.value === theme))
    if (themeSelect) themeSelect.value = theme
    if (gamemodeRadios) gamemodeRadios.forEach(r => r.checked = (r.value === gameMode))
    renderBoard(gridManager.rows, gridManager.cols)
    inputLocked = false
  } catch (e) { showNotification('Không thể áp dụng trò chơi đã lưu', 1400) }
}

// Saved games (slots) helpers
function _getSavedGames () {
  try { const raw = localStorage.getItem('noi-saved-games'); return raw ? JSON.parse(raw) : [] } catch (e) { return [] }
}
function _setSavedGames (arr) {
  try { localStorage.setItem('noi-saved-games', JSON.stringify(arr)) } catch (e) {}
}
function _makeId () { return String(Date.now()) + '-' + Math.floor(Math.random() * 9000 + 1000) }
function saveToSlot (payload, opts = {}) {
  try {
    const slots = _getSavedGames()
    const maxSlots = 5
    const id = opts.id || _makeId()
    const entry = { id, name: payload.name || ('Lưu ' + new Date().toLocaleString()), ts: payload.ts || Date.now(), payload, remote: false, remoteInfo: null }
    if (opts.overwriteId) { // replace
      const idx = slots.findIndex(s => s.id === opts.overwriteId)
      if (idx >= 0) slots[idx] = entry; else slots.unshift(entry)
    } else {
      // put on top
      slots.unshift(entry)
      // dedupe by name+board? keep simple
      while (slots.length > maxSlots) slots.pop()
    }
    _setSavedGames(slots)
    return entry.id
  } catch (e) { return null }
}
function removeSavedSlot (id) { try { const s = _getSavedGames(); const n = s.filter(x => x.id !== id); _setSavedGames(n) } catch (e) {} }
let __selected_save_id = null
function renderSavedGamesList () {
  const wrap = document.getElementById('saved-games-list'); if (!wrap) return
  wrap.innerHTML = ''
  const slots = _getSavedGames()
  // update saved count display
  const countEl = document.getElementById('saved-count'); if (countEl) countEl.textContent = `Đã lưu ${slots.length}/5 bản ghi`
  if (!slots || slots.length === 0) { wrap.innerHTML = '<div class="saved-empty">Chưa có bản lưu nào</div>'; __selected_save_id = null; return }
  slots.forEach((s) => {
    const el = document.createElement('div'); el.className = 'saved-row'
    el.style.padding = '8px'; el.style.borderBottom = '1px solid #eee'; el.style.cursor = 'pointer'
    el.dataset.saveId = s.id
    el.innerHTML = `<div class="saved-row-body"><div><strong>${escapeHtml(s.name || 'Lưu')}</strong><div class="saved-row-time">${new Date(s.ts || Date.now()).toLocaleString()}${s.remote ? ' • Đã sync' : ''}</div></div><div class="saved-row-level">Level ${((s.payload || {}).levelIndex || 0) + 1}</div></div>`
    el.addEventListener('click', () => {
      // highlight
      wrap.querySelectorAll('.saved-row').forEach(r => r.style.background = '')
      el.style.background = 'rgba(0,0,0,0.03)'
      __selected_save_id = s.id
      const msg = `Chọn "${s.name}" - ${new Date(s.ts || Date.now()).toLocaleString()}`
      const rm = document.getElementById('resume-msg'); if (rm) rm.textContent = msg
    })
    wrap.appendChild(el)
  })
  // preselect first
  if (slots.length > 0) { __selected_save_id = slots[0].id; const first = wrap.querySelector('[data-save-id]'); if (first) { first.style.background = 'rgba(0,0,0,0.03)'; const rm = document.getElementById('resume-msg'); if (rm) rm.textContent = `Chọn "${slots[0].name}" - ${new Date(slots[0].ts || Date.now()).toLocaleString()}` } }
}

function autoSave () {
  try {
    if (!gridManager) return
    const payload = { ts: Date.now(), levelIndex: currentLevelIndex, board: gridManager.getPaddedBoard(), rows: gridManager.rows, cols: gridManager.cols, types: gridManager.types, scoreState: scoreMgr ? scoreMgr.getState() : null, flips: scoreMgr ? scoreMgr.flips : 0, gameMode, theme }
    // store a single autosave snapshot (local only) to reduce saved-slots churn
    try { localStorage.setItem('noi-autosave', JSON.stringify(payload)) } catch (e) {}
  } catch (e) {}
}

async function startLevel (index) {
  currentLevelIndex = Math.max(0, Math.min(index, levels.length - 1))
  const lvl = levels[currentLevelIndex]
  document.getElementById('level').textContent = currentLevelIndex + 1
  const levelNameEl = document.getElementById('noi-level-name')
  const levelGridEl = document.getElementById('noi-level-grid')
  if (levelNameEl) levelNameEl.textContent = lvl.name || 'Level'
  if (levelGridEl) levelGridEl.textContent = `${lvl.rows}x${lvl.cols}`
  const settingsLevelLabel = document.getElementById('settings-level-label')
  if (settingsLevelLabel) settingsLevelLabel.textContent = String(currentLevelIndex + 1)
  if (lvl.theme) {
    theme = lvl.theme
    if (themeRadios) themeRadios.forEach(r => { r.checked = (r.value === theme) })
    if (themeSelect) themeSelect.value = theme
  }
  // create grid manager with level config
  gridManager = new GridManager(lvl.rows, lvl.cols, lvl.types, { gravity: lvl.gravity })
  // ensure solvable
  let attempts = 0; do { gridManager.generateBoard(); attempts++; if (attempts > 500) break } while (!findAnyMatch(gridManager.getPaddedBoard(), lvl.rows, lvl.cols))
  // setup effect manager and score manager
  setupEffectManager(lvl.rows, lvl.cols)
  if (scoreMgr) scoreMgr.stop(); scoreMgr = new ScoreManager({ timeLimit: lvl.timeLimit, basePoints: lvl.basePoints, onTick: onScoreTick })
  // reset flip counter
  scoreMgr.flips = 0
  // timer will start on first user tile click (starts when player first interacts)
  document.getElementById('score-value').textContent = scoreMgr.score
  document.getElementById('combo-value').textContent = '1x'
  const fc = document.getElementById('flip-count'); if (fc) fc.textContent = '0'
  renderBoard(lvl.rows, lvl.cols)
}

function onScoreTick (state) {
  const prog = document.getElementById('progress'); if (prog) { const w = Math.max(0, (state.timeLeft / scoreMgr.timeLimit) * 100); prog.style.width = w + '%' }
  document.getElementById('score-value').textContent = state.score
  document.getElementById('combo-value').textContent = (state.combo > 0 ? state.combo + 'x' : '1x')
  const elapsedEl = document.getElementById('elapsed-value')
  if (elapsedEl && scoreMgr) { const elapsedMs = Math.max(0, Math.round((scoreMgr.timeLimit - state.timeLeft) * 1000)); elapsedEl.textContent = formatDuration(elapsedMs) }
}

function saveSettings () {
  try {
    const s = { default: !!(chkDefault && chkDefault.checked), gamemode: (document.querySelector('input[name="gamemode"]:checked') || { value: 'hold' }).value, theme: (document.querySelector('input[name="theme"]:checked') || { value: theme || 'abstract' }).value }
    localStorage.setItem('noi-settings', JSON.stringify(s))
    localStorage.setItem('noi-gamemode', s.gamemode)
    localStorage.setItem('noi-theme', s.theme)
    theme = s.theme || 'abstract'
    return s
  } catch (e) { return null }
}

function loadSettings () {
  try {
    const raw = localStorage.getItem('noi-settings')
    const def = { default: true, gamemode: 'hold', theme: 'abstract' }
    const s = raw ? Object.assign(def, JSON.parse(raw)) : def
    // reflect UI
    if (chkDefault) chkDefault.checked = !!s.default
    // game mode (persisted separately)
    const gm = localStorage.getItem('noi-gamemode') || s.gamemode || 'hold'
    if (gamemodeRadios) gamemodeRadios.forEach(r => r.checked = (r.value === gm))
    gameMode = gm
    const th = localStorage.getItem('noi-theme') || s.theme || 'abstract'
    if (themeRadios) themeRadios.forEach(r => r.checked = (r.value === th))
    if (themeSelect) themeSelect.value = th
    theme = th
    return s
  } catch (e) { return { default: true, gamemode: 'hold', theme: 'abstract' } }
}

async function renderLeaderboard () {
  const list = document.getElementById('leaderboard-list'); if (!list) return
  list.innerHTML = 'Đang tải...'
  const levelId = levels[currentLevelIndex].id

  const renderRows = (rows) => {
    list.innerHTML = ''
    const header = document.createElement('div')
    header.className = 'leader-row header'
    header.innerHTML = '<div class="col rank">#</div><div class="col name">Tên</div><div class="col score">Điểm</div><div class="col flips">Lật</div><div class="col duration">Thời gian</div><div class="col ts">Lưu</div>'
    list.appendChild(header)
    rows.forEach((r, i) => {
      const tr = document.createElement('div'); tr.className = 'leader-row'
      tr.innerHTML = `<div class="col rank">${i + 1}</div><div class="col name">${escapeHtml(r.name || '---')}</div><div class="col score">${r.score || 0}</div><div class="col flips">${r.flips || 0}</div><div class="col duration">${formatDuration(r.duration)}</div><div class="col ts">${new Date(r.ts || Date.now()).toLocaleString()}</div>`
      list.appendChild(tr)
    })
  }

  const key = `noi-hinh-hs-${levelId}`
  const raw = localStorage.getItem(key)
  const arr = raw ? JSON.parse(raw) : []
  arr.sort((a, b) => (a.flips || 0) - (b.flips || 0) || (a.duration || 0) - (b.duration || 0) || (b.score || 0) - (a.score || 0) || (a.ts || 0) - (b.ts || 0))
  if (arr.length === 0) { list.textContent = 'Chưa có kết quả'; return }
  renderRows(arr)
}

function formatDuration (ms) { if (ms == null) return '-'; const s = Math.floor(ms / 1000); const mm = Math.floor(s / 60).toString().padStart(2, '0'); const ss = (s % 60).toString().padStart(2, '0'); return `${mm}:${ss}` }

function escapeHtml (s) { return String(s).replace(/[&<>\"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c])) }

// hint and shuffle handlers
function setupControls () {
  // Hint button
  const hb = document.getElementById('btn-hint')
  if (hb) {
    hb.addEventListener('click', () => {
      if (inputLocked) return
      const pair = findAnyMatch(gridManager.getPaddedBoard(), gridManager.rows, gridManager.cols)
      if (pair) {
        const a = { r: pair.a[0] - 1, c: pair.a[1] - 1 }; const b = { r: pair.b[0] - 1, c: pair.b[1] - 1 }
        const tiles = boardEl.querySelectorAll('.tile')
        tiles.forEach(t => {
          if (Number(t.dataset.r) === a.r && Number(t.dataset.c) === a.c) t.classList.add('selected')
          if (Number(t.dataset.r) === b.r && Number(t.dataset.c) === b.c) t.classList.add('selected')
        })
        setTimeout(() => { boardEl.querySelectorAll('.tile.selected').forEach(t => t.classList.remove('selected')) }, 1000)
      } else {
        gridManager.shuffleInPlace(); renderBoard(gridManager.rows, gridManager.cols); sound.playShuffle()
      }
    })
  }

  // Shuffle
  const sb = document.getElementById('btn-shuffle')
  if (sb) sb.addEventListener('click', () => { if (inputLocked) return; gridManager.shuffleInPlace(); renderBoard(gridManager.rows, gridManager.cols); sound.playShuffle() })

  // Pause / Resume
  if (pauseBtn) {
    pauseBtn.addEventListener('click', () => {
      if (!scoreMgr) return
      if (pauseBtn.dataset.paused === '1') {
      // resume
        scoreMgr.start(); pauseBtn.textContent = 'Tạm dừng'; pauseBtn.dataset.paused = '0'; inputLocked = false
      } else {
        scoreMgr.stop(); pauseBtn.textContent = 'Tiếp tục'; pauseBtn.dataset.paused = '1'; inputLocked = true
      }
    })
  }

  // Settings
  if (settingsBtn) settingsBtn.addEventListener('click', () => { if (settingsModal) settingsModal.classList.remove('hidden') })
  if (settingsCloseBtn) settingsCloseBtn.addEventListener('click', () => { if (settingsModal) settingsModal.classList.add('hidden') })
  if (chkDefault) {
    chkDefault.addEventListener('change', (e) => {
      if (e.target.checked) {
        if (gamemodeRadios) gamemodeRadios.forEach(r => { if (r.value === 'hold') r.checked = true })
        if (themeRadios) themeRadios.forEach(r => { if (r.value === theme) r.checked = true })
        saveSettings()
      }
    })
  }

  // Leaderboard
  if (leaderboardBtn) leaderboardBtn.addEventListener('click', () => { renderLeaderboard(); if (leaderboardModal) leaderboardModal.classList.remove('hidden') })
  if (leaderboardCloseBtn) leaderboardCloseBtn.addEventListener('click', () => { if (leaderboardModal) leaderboardModal.classList.add('hidden') })

  // New Game (restart to Level 1) using custom modal confirmation
  const newGameBtn = document.getElementById('btn-new-game')
  const restartModal = document.getElementById('restart-confirm')
  const restartText = document.getElementById('restart-confirm-text')
  const restartCancel = document.getElementById('btn-cancel-restart')
  const restartConfirm = document.getElementById('btn-confirm-restart')
  if (newGameBtn) {
    newGameBtn.addEventListener('click', () => {
      try {
        const scoreNow = scoreMgr ? (scoreMgr.score || 0) : 0
        const msg = scoreNow > 0 ? 'Bạn có muốn huỷ bỏ số điểm hiện tại và bắt đầu trò chơi mới?' : 'Bắt đầu trò chơi mới?'
        if (restartText) restartText.textContent = msg
        if (restartModal) restartModal.classList.remove('hidden')
      } catch (e) { showNotification('Không thể mở xác nhận', 1200) }
    })
  }
  if (restartCancel) restartCancel.addEventListener('click', () => { if (restartModal) restartModal.classList.add('hidden') })
  if (restartConfirm) {
    restartConfirm.addEventListener('click', () => {
      try {
        if (restartModal) restartModal.classList.add('hidden')
        // restart to level 1 (index 0)
        startLevel(0)
        inputLocked = false
        showNotification('Bắt đầu trò chơi mới (Level 1)', 1200)
      } catch (e) { showNotification('Không thể khởi động lại trò chơi', 1200) }
    })
  }

  // Game mode button/modal
  const gmBtn = document.getElementById('btn-game-mode')
  if (gmBtn) gmBtn.addEventListener('click', () => { if (settingsModal) settingsModal.classList.remove('hidden') })
  if (gamemodeCloseBtn) gamemodeCloseBtn.addEventListener('click', () => { if (gamemodeModal) gamemodeModal.classList.add('hidden') })
  if (gamemodeRadios) {
    gamemodeRadios.forEach(r => r.addEventListener('change', () => {
      if (r.checked) {
        gameMode = r.value; localStorage.setItem('noi-gamemode', gameMode) // if user changed away from default, unset default checkbox
        if (r.value !== 'hold' && chkDefault) chkDefault.checked = false; saveSettings(); showNotification('Chế độ: ' + (gameMode === 'hold' ? 'Giữ vị trí' : gameMode === 'auto-drop' ? 'Tự động rơi' : 'Xáo trộn'), 1200)
      }
    }))
  }

  // Theme selection
  if (themeSelect) {
    themeSelect.addEventListener('change', () => {
      theme = themeSelect.value || theme
      localStorage.setItem('noi-theme', theme)
      if (themeRadios) themeRadios.forEach(r => { r.checked = (r.value === theme) })
      if (chkDefault) chkDefault.checked = false
      saveSettings()
      if (gridManager) renderBoard(gridManager.rows, gridManager.cols)
    })
  }
  if (themeRadios) {
    themeRadios.forEach(r => r.addEventListener('change', () => {
      if (r.checked) {
        theme = r.value; localStorage.setItem('noi-theme', theme) // if user changed away from default, unset default checkbox
        if (themeSelect) themeSelect.value = theme
        if (r.value !== 'abstract' && chkDefault) chkDefault.checked = false; saveSettings(); showNotification('Chủ đề: ' + (theme === 'abstract' ? 'Trừu tượng' : theme === 'animals' ? 'Động vật' : 'Số'), 1200); renderBoard(gridManager.rows, gridManager.cols)
      }
    }))
  }

  // overlay buttons
  // Saved records button (open saved-games list)
  if (savedRecordsBtn) savedRecordsBtn.addEventListener('click', () => { renderSavedGamesList(); if (resumeModal) resumeModal.classList.remove('hidden') })

  // Autosave prompt buttons
  if (autosaveContinueBtn) {
    autosaveContinueBtn.addEventListener('click', () => {
      try {
        const rawAuto = localStorage.getItem('noi-autosave')
        const auto = rawAuto ? JSON.parse(rawAuto) : null
        if (auto) { applySavedGame(auto); showNotification('Tiếp tục từ bản lưu tự động', 1400) }
      } catch (e) {}
      if (autosavePrompt) autosavePrompt.classList.add('hidden')
    })
  }
  if (autosaveRestartBtn) {
    autosaveRestartBtn.addEventListener('click', () => {
      try { removeSavedSlot('auto-save') } catch (e) {}
      try { localStorage.removeItem('noi-autosave') } catch (e) {}
      if (autosavePrompt) autosavePrompt.classList.add('hidden')
      // restart current level (new board)
      startLevel(currentLevelIndex)
      inputLocked = false
      showNotification('Bắt đầu lại (bản lưu tự động đã bị xóa)', 1400)
    })
  }
  if (autosaveCloseBtn) autosaveCloseBtn.addEventListener('click', () => { if (autosavePrompt) autosavePrompt.classList.add('hidden') })
  // Save score: open custom modal (avoid browser prompt)
  const saveBtn = document.getElementById('btn-save-score')
  const saveModal = document.getElementById('save-score-modal')
  const saveNameInput = document.getElementById('save-score-name')
  const saveConfirm = document.getElementById('btn-save-score-confirm')
  const saveCancel = document.getElementById('btn-save-score-cancel')
  if (saveBtn) saveBtn.addEventListener('click', () => { if (saveModal) { saveModal.classList.remove('hidden'); if (saveNameInput) saveNameInput.value = localStorage.getItem('last-player-name') || ''; if (saveNameInput) saveNameInput.focus() } })
  if (saveCancel) saveCancel.addEventListener('click', () => { if (saveModal) saveModal.classList.add('hidden') })
  if (saveConfirm) {
    saveConfirm.addEventListener('click', async () => {
      const name = (saveNameInput && saveNameInput.value && saveNameInput.value.trim()) ? saveNameInput.value.trim() : ''
      if (!name) { showNotification('Vui lòng nhập tên', 1200); return }
      try {
        const ok = await scoreMgr.saveScore(name, levels[currentLevelIndex].id)
        showNotification(ok ? 'Đã lưu điểm (server)' : 'Đã lưu điểm (cục bộ)', 1400)
        localStorage.setItem('last-player-name', name)
        if (saveModal) saveModal.classList.add('hidden')
      } catch (e) { showNotification('Lưu điểm thất bại', 1400) }
    })
  }

  // Save game (progress) handlers
  if (saveGameBtn) saveGameBtn.addEventListener('click', () => { if (saveGameModal) { saveGameModal.classList.remove('hidden'); if (saveGameNameInput) saveGameNameInput.value = ''; if (saveGameNameInput) saveGameNameInput.focus() } })
  if (saveGameCancel) saveGameCancel.addEventListener('click', () => { if (saveGameModal) saveGameModal.classList.add('hidden') })
  if (saveGameConfirm) {
    saveGameConfirm.addEventListener('click', () => {
      const name = (saveGameNameInput && saveGameNameInput.value && saveGameNameInput.value.trim()) ? saveGameNameInput.value.trim() : ''
      if (!name) { showNotification('Vui lòng nhập tên lưu', 1200); return }
      try {
        const payload = { name, ts: Date.now(), levelIndex: currentLevelIndex, board: gridManager.getPaddedBoard(), rows: gridManager.rows, cols: gridManager.cols, types: gridManager.types, scoreState: scoreMgr ? scoreMgr.getState() : null, flips: scoreMgr ? scoreMgr.flips : 0, gameMode, theme }
        const savedId = saveToSlot(payload)
        localStorage.setItem('noi-saved-name', name)
        if (saveGameModal) saveGameModal.classList.add('hidden')
        showNotification('Trò chơi đã được lưu', 1400)
        // update resume list if open
        renderSavedGamesList()
      } catch (e) { showNotification('Lưu trò chơi thất bại', 1400) }
    })
  }

  // Resume saved game controls
  if (resumeContinueBtn) {
    resumeContinueBtn.addEventListener('click', () => {
      try {
        const slots = _getSavedGames()
        let entry = null
        if (__selected_save_id) { entry = slots.find(x => x.id === __selected_save_id) }
        if (!entry && slots.length > 0) entry = slots[0]
        if (!entry) { if (resumeModal) resumeModal.classList.add('hidden'); showNotification('Không có bản lưu để tiếp tục', 1200); return }
        applySavedGame(entry.payload)
        if (resumeModal) resumeModal.classList.add('hidden')
        showNotification('Tiếp tục trò chơi đã lưu: ' + (entry.name || ''), 1400)
      } catch (e) { showNotification('Không thể tiếp tục trò chơi đã lưu', 1400) }
    })
  }
  if (resumeDiscardBtn) resumeDiscardBtn.addEventListener('click', () => { if (resumeModal) resumeModal.classList.add('hidden') })
  if (resumeDeleteBtn) resumeDeleteBtn.addEventListener('click', () => { try { if (!__selected_save_id) { showNotification('Chưa chọn mục để xóa', 1200); return } removeSavedSlot(__selected_save_id); renderSavedGamesList(); __selected_save_id = null; showNotification('Đã xóa bản lưu', 1200) } catch (e) { showNotification('Không thể xóa bản lưu', 1200) } })
  const nextBtn = document.getElementById('btn-next-level'); if (nextBtn) nextBtn.addEventListener('click', () => { showOverlay(false); const next = Math.min(currentLevelIndex + 1, levels.length - 1); startLevel(next); inputLocked = false })
  const replayBtn = document.getElementById('btn-replay'); if (replayBtn) replayBtn.addEventListener('click', () => { showOverlay(false); startLevel(currentLevelIndex); inputLocked = false })
}

export async function initGame (opts = {}) {
  await ensureUI(opts.container)
  await loadLevels()
  // load settings and apply
  loadSettings()
  // persist defaults on first visit so device remembers them
  try { if (!localStorage.getItem('noi-settings')) saveSettings() } catch (e) {}
  setupControls()
  const startIdx = Number.isFinite(opts.startLevelIndex) ? opts.startLevelIndex : 0
  await startLevel(startIdx)
  // If a saved game exists on this device, offer to resume
  try {
    // show saved-games list if any (manual saves only)
    const slots = _getSavedGames() || []
    // cleanup legacy auto-save entries stored as regular slots
    const cleaned = slots.filter(s => !(s && (s.id === 'auto-save' || (s.name && String(s.name).toLowerCase().includes('auto-save')))))
    if (cleaned.length !== slots.length) _setSavedGames(cleaned)
    if (cleaned && cleaned.length > 0) {
      renderSavedGamesList()
      if (resumeModal) {
        resumeModal.classList.remove('hidden')
        const countEl = document.getElementById('saved-count'); if (countEl) countEl.textContent = `Đã lưu ${cleaned.length}/5 bản ghi`
        const rm = document.getElementById('resume-msg'); if (rm) rm.textContent = `Tìm thấy ${cleaned.length} bản lưu trên thiết bị này.`
      }
    } else {
      // check a dedicated autosave snapshot key (single final snapshot)
      const rawAuto = localStorage.getItem('noi-autosave')
      const auto = rawAuto ? JSON.parse(rawAuto) : null
      if (auto && autosavePrompt) {
        const msgEl = document.getElementById('autosave-msg'); if (msgEl) msgEl.textContent = `Tìm thấy bản lưu tự động: ${new Date(auto.ts || Date.now()).toLocaleString()}. Bạn có muốn tiếp tục?`
        autosavePrompt.classList.remove('hidden')
      }
    }
  } catch (e) { /* ignore resume errors */ }
  // expose minimal public API for SDK embedding
  __noi_game_api = {
    startLevel: (idx) => startLevel(idx),
    saveScore: async (name) => scoreMgr ? await scoreMgr.saveScore(name, levels[currentLevelIndex].id) : false,
    getState: () => scoreMgr ? scoreMgr.getState() : null,
    renderLeaderboard,
    stop: () => { try { if (scoreMgr) scoreMgr.stop(); if (effectManager && typeof effectManager.stop === 'function') effectManager.stop(); window.__NOI_INIT__ = false; return true } catch (e) { return false } }
  }
  try { window.__NOI_GAME_API__ = __noi_game_api } catch (e) {}
  // debounce resize to avoid frequent canvas resizes and reflows
  let __noi_resize_timer = null
  // auto-save when user leaves or hides the page
  try {
    window.addEventListener('beforeunload', () => { autoSave() })
    document.addEventListener('visibilitychange', () => { if (document.visibilityState === 'hidden') autoSave() })
  } catch (e) {}
  window.addEventListener('resize', () => {
    if (__noi_resize_timer) clearTimeout(__noi_resize_timer)
    __noi_resize_timer = setTimeout(() => {
      if (gridManager) setupEffectManager(gridManager.rows, gridManager.cols)
      renderBoard(gridManager.rows, gridManager.cols)
    }, 120)
  })
  // update overlay position on scroll as well (throttled)
  let __noi_scroll_timer = null
  window.addEventListener('scroll', () => {
    if (__noi_scroll_timer) clearTimeout(__noi_scroll_timer)
    __noi_scroll_timer = setTimeout(() => { try { if (effectManager && typeof effectManager.updatePosition === 'function') effectManager.updatePosition() } catch (e) {} }, 80)
  }, { passive: true })
}

// auto-init when loaded directly in the browser (index.html)
if (typeof window !== 'undefined' && !window.__NOI_INIT__) { window.__NOI_INIT__ = true; initGame() }

// SDK helpers
export function getGameAPI () { return __noi_game_api }

export async function destroyGame () {
  try { if (__noi_game_api && typeof __noi_game_api.stop === 'function') await __noi_game_api.stop(); window.__NOI_INIT__ = false } catch (e) {}
}
// live-reload test: appended by agent
