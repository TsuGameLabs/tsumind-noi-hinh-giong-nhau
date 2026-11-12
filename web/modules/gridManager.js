export default class GridManager {
  constructor (rows, cols, types = 12, config = {}) {
    this.rows = rows
    this.cols = cols
    this.types = types
    this.config = Object.assign({ gravity: 'down' }, config)
    this.pRows = rows + 2
    this.pCols = cols + 2
    this.board = this._createEmptyBoard()
  }

  _createEmptyBoard () {
    const b = new Array(this.pRows)
    for (let r = 0; r < this.pRows; r++) {
      b[r] = new Array(this.pCols).fill(0)
    }
    return b
  }

  generateBoard () {
    const total = this.rows * this.cols
    const pairCount = Math.floor(total / 2)
    const ids = []
    for (let i = 0; i < pairCount; i++) {
      const id = (i % this.types) + 1
      ids.push(id, id)
    }
    if (total % 2 === 1) { ids.push(0) }
    // shuffle ids
    for (let i = ids.length - 1; i > 0; i--) { const j = Math.floor(Math.random() * (i + 1)); [ids[i], ids[j]] = [ids[j], ids[i]] }
    this.board = this._createEmptyBoard()
    let k = 0
    for (let r = 1; r <= this.rows; r++) {
      for (let c = 1; c <= this.cols; c++) {
        this.board[r][c] = ids[k++] || 0
      }
    }
  }

  shuffleInPlace () {
    const vals = []
    for (let r = 1; r <= this.rows; r++) for (let c = 1; c <= this.cols; c++) vals.push(this.board[r][c])
    for (let i = vals.length - 1; i > 0; i--) { const j = Math.floor(Math.random() * (i + 1)); [vals[i], vals[j]] = [vals[j], vals[i]] }
    let k = 0
    for (let r = 1; r <= this.rows; r++) for (let c = 1; c <= this.cols; c++) this.board[r][c] = vals[k++] || 0
  }

  swapRandom () {
    const coords = []
    for (let r = 1; r <= this.rows; r++) for (let c = 1; c <= this.cols; c++) if (this.board[r][c] !== 0) coords.push([r, c])
    if (coords.length < 2) return
    const i = Math.floor(Math.random() * coords.length)
    let j = Math.floor(Math.random() * coords.length)
    while (j === i) j = Math.floor(Math.random() * coords.length)
    const a = coords[i]; const b = coords[j]
    const t = this.board[a[0]][a[1]]; this.board[a[0]][a[1]] = this.board[b[0]][b[1]]; this.board[b[0]][b[1]] = t
  }

  getPaddedBoard () { return this.board }

  // remove pair given interior zero-based coords
  removePair (aRow, aCol, bRow, bCol) {
    this.board[aRow + 1][aCol + 1] = 0
    this.board[bRow + 1][bCol + 1] = 0
  }

  applyGravity (mode) {
    if (!mode) mode = this.config.gravity
    if (mode === 'down') {
      for (let c = 1; c <= this.cols; c++) {
        const stack = []
        for (let r = 1; r <= this.rows; r++) if (this.board[r][c] !== 0) stack.push(this.board[r][c])
        let r = this.rows
        for (let i = stack.length - 1; i >= 0; i--) { this.board[r][c] = stack[i]; r-- }
        for (;r >= 1; r--) this.board[r][c] = 0
      }
    } else if (mode === 'left') {
      for (let r = 1; r <= this.rows; r++) {
        const stack = []
        for (let c = 1; c <= this.cols; c++) if (this.board[r][c] !== 0) stack.push(this.board[r][c])
        let c = 1
        for (let i = 0; i < stack.length; i++) { this.board[r][c] = stack[i]; c++ }
        for (;c <= this.cols; c++) this.board[r][c] = 0
      }
    } else if (mode === 'right') {
      for (let r = 1; r <= this.rows; r++) {
        const stack = []
        for (let c = 1; c <= this.cols; c++) if (this.board[r][c] !== 0) stack.push(this.board[r][c])
        let c = this.cols
        for (let i = stack.length - 1; i >= 0; i--) { this.board[r][c] = stack[i]; c-- }
        for (;c >= 1; c--) this.board[r][c] = 0
      }
    }
  }
}
