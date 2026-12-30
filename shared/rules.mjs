/**
 * The rules every engine has to follow, used only to generate rules-cases.json.
 * Cells are 0 (empty), 1 (X) or 2 (O), in reading order.
 */
const LINES = [
  [0, 1, 2],
  [3, 4, 5],
  [6, 7, 8],
  [0, 3, 6],
  [1, 4, 7],
  [2, 5, 8],
  [0, 4, 8],
  [2, 4, 6],
];
export const DRAW = 3;

/** `winner` is 0 while the game goes on, 1 or 2 for a win, 3 for a draw. */
export function outcome(cells) {
  for (const line of LINES) {
    const [a, b, c] = line;
    if (cells[a] && cells[a] === cells[b] && cells[a] === cells[c]) return { winner: cells[a], line };
  }
  return { winner: cells.includes(0) ? 0 : DRAW, line: null };
}

/** Higher is better for `player`, who moves next. Quick wins and late losses count for more. */
function score(cells, player, depth) {
  const { winner } = outcome(cells);
  if (winner === DRAW) return 0;
  if (winner) return depth - 10;
  let best = -Infinity;
  for (let cell = 0; cell < 9; cell++) {
    if (cells[cell]) continue;
    cells[cell] = player;
    best = Math.max(best, -score(cells, 3 - player, depth + 1));
    cells[cell] = 0;
  }
  return best;
}

/** The best move, and the lowest square among equally good ones. */
export function hardMove(board, player) {
  const cells = [...board];
  let [best, move] = [-Infinity, -1];
  for (let cell = 0; cell < 9; cell++) {
    if (cells[cell]) continue;
    cells[cell] = player;
    const value = -score(cells, 3 - player, 1);
    cells[cell] = 0;
    if (value > best) [best, move] = [value, cell];
  }
  return move;
}

/** Every board that can be reached, with its outcome and the move Hard makes. */
export function makeCases() {
  const [outcomes, hard, seen] = [[], [], new Set()];
  const visit = (cells, player) => {
    const board = cells.join('');
    if (seen.has(board)) return;
    seen.add(board);
    const { winner, line } = outcome(cells);
    outcomes.push({ board, winner, line });
    if (winner) return;
    hard.push({ board, player, move: hardMove(cells, player) });
    cells.forEach((cell, i) => cell || visit(cells.with(i, player), 3 - player));
  };
  visit(Array(9).fill(0), 1);
  return { outcomes, hard };
}
