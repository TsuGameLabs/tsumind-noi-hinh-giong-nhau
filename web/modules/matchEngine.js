export function findPath (board, ar, ac, br, bc) {
  // board is padded (rows+2 x cols+2). ar,ac,br,bc are padded coordinates.
  if (ar === br && ac === bc) return null
  if (board[ar][ac] === 0 || board[br][bc] === 0) return null
  if (board[ar][ac] !== board[br][bc]) return null

  const ROWS = board.length
  const COLS = board[0].length
  const dirs = [[-1, 0], [0, 1], [1, 0], [0, -1]] // up,right,down,left
  const INF = 1e9
  const visited = new Array(ROWS).fill(0).map(() => new Array(COLS).fill(0).map(() => new Array(4).fill(INF)))
  const parents = new Map()
  function key (x, y, d) { return `${x},${y},${d}` }

  const queue = []
  // start from the source without direction
  queue.push({ x: ar, y: ac, dir: -1, turns: 0 })
  const startKey = key(ar, ac, -1)
  parents.set(startKey, null)

  while (queue.length) {
    const s = queue.shift()
    for (let d = 0; d < 4; d++) {
      const nx = s.x + dirs[d][0]
      const ny = s.y + dirs[d][1]
      const newTurns = (s.dir === -1 || s.dir === d) ? s.turns : (s.turns + 1)
      if (newTurns > 2) continue
      if (nx < 0 || nx >= ROWS || ny < 0 || ny >= COLS) continue
      // if reached destination
      if (nx === br && ny === bc) {
        const endKey = key(nx, ny, d)
        parents.set(endKey, key(s.x, s.y, s.dir))
        return buildPath(endKey, parents, ar, ac)
      }
      if (board[nx][ny] !== 0) continue // blocked
      if (visited[nx][ny][d] <= newTurns) continue
      visited[nx][ny][d] = newTurns
      const curKey = key(nx, ny, d)
      parents.set(curKey, key(s.x, s.y, s.dir))
      queue.push({ x: nx, y: ny, dir: d, turns: newTurns })
    }
  }
  return null

  function buildPath (endKey, parents, sx, sy) {
    const path = []
    let cur = endKey
    while (cur) {
      const [x, y, d] = cur.split(',').map(Number)
      path.unshift([x, y])
      const p = parents.get(cur)
      if (!p) break
      if (p === `${sx},${sy},-1`) { path.unshift([sx, sy]); break }
      cur = p
    }
    return compress(path)
  }

  function compress (pts) {
    if (!pts || pts.length === 0) return pts
    const res = [pts[0]]
    for (let i = 1; i < pts.length; i++) {
      const p = pts[i]
      const last = res[res.length - 1]
      if (res.length === 1) { res.push(p); continue }
      const prev = res[res.length - 2]
      const dir1 = [last[0] - prev[0], last[1] - prev[1]]
      const dir2 = [p[0] - last[0], p[1] - last[1]]
      if (dir1[0] === dir2[0] && dir1[1] === dir2[1]) {
        res[res.length - 1] = p // extend segment
      } else {
        res.push(p)
      }
    }
    return res
  }
}
