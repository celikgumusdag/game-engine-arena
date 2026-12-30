/// The rules of Tic Tac Toe. Boards are arrays of nine cells in reading order.

enum CELL { NONE, X, O, DRAW }

/// The winner (CELL.NONE while the game goes on) and the winning cells, or undefined.
/// @param {Array<Real>} _board
function rules_outcome(_board) {
	static _lines = [
		[0, 1, 2], [3, 4, 5], [6, 7, 8],
		[0, 3, 6], [1, 4, 7], [2, 5, 8],
		[0, 4, 8], [2, 4, 6],
	];
	for (var i = 0; i < 8; i++) {
		var _line = _lines[i];
		var _first = _board[_line[0]];
		if (_first != CELL.NONE && _first == _board[_line[1]] && _first == _board[_line[2]]) {
			return { winner: _first, line: _line };
		}
	}
	return { winner: array_contains(_board, CELL.NONE) ? CELL.NONE : CELL.DRAW, line: undefined };
}

/// @param {Real} _player
function rules_opponent(_player) {
	return (_player == CELL.X) ? CELL.O : CELL.X;
}

/// A random free cell.
/// @param {Array<Real>} _board
function rules_easy_move(_board) {
	var _free = [];
	for (var i = 0; i < 9; i++) {
		if (_board[i] == CELL.NONE) array_push(_free, i);
	}
	return _free[irandom(array_length(_free) - 1)];
}

/// The best cell: win soon, lose late, and take the lowest cell among equally good ones.
/// @param {Array<Real>} _board
/// @param {Real} _player
function rules_hard_move(_board, _player) {
	var _cells = variable_clone(_board);
	var _best = -100;
	var _move = -1;
	for (var i = 0; i < 9; i++) {
		if (_cells[i] != CELL.NONE) continue;
		_cells[i] = _player;
		var _value = -rules_score(_cells, rules_opponent(_player), 1);
		_cells[i] = CELL.NONE;
		if (_value > _best) {
			_best = _value;
			_move = i;
		}
	}
	return _move;
}

/// @param {Array<Real>} _cells
/// @param {Real} _player
/// @param {Real} _depth
function rules_score(_cells, _player, _depth) {
	var _winner = rules_outcome(_cells).winner;
	if (_winner == CELL.DRAW) return 0;
	if (_winner != CELL.NONE) return _depth - 10;
	var _best = -100;
	for (var i = 0; i < 9; i++) {
		if (_cells[i] != CELL.NONE) continue;
		_cells[i] = _player;
		_best = max(_best, -rules_score(_cells, rules_opponent(_player), _depth + 1));
		_cells[i] = CELL.NONE;
	}
	return _best;
}
