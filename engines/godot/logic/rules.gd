class_name Rules
## The rules of Tic Tac Toe. Boards are nine cells in reading order.

const EMPTY := 0
const X := 1
const O := 2
const DRAW := 3
const LINES := [
	[0, 1, 2], [3, 4, 5], [6, 7, 8],
	[0, 3, 6], [1, 4, 7], [2, 5, 8],
	[0, 4, 8], [2, 4, 6],
]


## `winner` is EMPTY while the game goes on. `line` holds the three winning cells, or nothing.
static func outcome(board: PackedInt32Array) -> Dictionary:
	for line: Array in LINES:
		var first := board[line[0]]
		if first != EMPTY and first == board[line[1]] and first == board[line[2]]:
			return {winner = first, line = PackedInt32Array(line)}
	return {winner = EMPTY if EMPTY in board else DRAW, line = PackedInt32Array()}


static func opponent(player: int) -> int:
	return O if player == X else X


## A random free cell.
static func easy_move(board: PackedInt32Array, rng: RandomNumberGenerator) -> int:
	var free := PackedInt32Array()
	for cell in 9:
		if board[cell] == EMPTY:
			free.append(cell)
	return free[rng.randi_range(0, free.size() - 1)]


## The best cell: win soon, lose late, and take the lowest cell among equally good ones.
static func hard_move(board: PackedInt32Array, player: int) -> int:
	var cells := board.duplicate()
	var best := -100
	var move := -1
	for cell in 9:
		if cells[cell] != EMPTY:
			continue
		cells[cell] = player
		var value := -_score(cells, opponent(player), 1)
		cells[cell] = EMPTY
		if value > best:
			best = value
			move = cell
	return move


static func _score(cells: PackedInt32Array, player: int, depth: int) -> int:
	var winner: int = outcome(cells).winner
	if winner == DRAW:
		return 0
	if winner != EMPTY:
		return depth - 10
	var best := -100
	for cell in 9:
		if cells[cell] != EMPTY:
			continue
		cells[cell] = player
		best = maxi(best, -_score(cells, opponent(player), depth + 1))
		cells[cell] = EMPTY
	return best
