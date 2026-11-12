import { findPath } from './matchEngine.js'

export function findAnyMatch (board, rows, cols) {
  for (let r = 1; r <= rows; r++) {
    for (let c = 1; c <= cols; c++) {
      const v = board[r][c]; if (v === 0) continue
      for (let r2 = r; r2 <= rows; r2++) {
        for (let c2 = (r2 === r ? c + 1 : 1); c2 <= cols; c2++) {
          if (board[r2][c2] !== v) continue
          const p = findPath(board, r, c, r2, c2)
          if (p) return { a: [r, c], b: [r2, c2] }
        }
      }
    }
  }
  return null
}
