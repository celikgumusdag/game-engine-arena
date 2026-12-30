/// One game: whose turn it is and which moves are allowed. X starts, and the computer plays O.

enum MODE { TWO_PLAYERS, EASY, HARD }

/// @param {Real} _mode
function Match(_mode) constructor {
	mode = _mode;

	static restart = function() {
		board = array_create(9, CELL.NONE);
		player = CELL.X;
		outcome = rules_outcome(board);
	};
	restart();

	static is_over = function() {
		return outcome.winner != CELL.NONE;
	};

	static is_computer_turn = function() {
		return mode != MODE.TWO_PLAYERS && player == CELL.O && !is_over();
	};

	/// A person's move. Returns false when it is not allowed.
	static play = function(_cell) {
		if (is_over() || is_computer_turn() || _cell < 0 || _cell > 8 || board[_cell] != CELL.NONE) return false;
		place(_cell);
		return true;
	};

	/// The computer's move. Returns the cell, or -1 when it is not the computer's turn.
	static play_computer = function() {
		if (!is_computer_turn()) return -1;
		var _cell = (mode == MODE.EASY) ? rules_easy_move(board) : rules_hard_move(board, player);
		place(_cell);
		return _cell;
	};

	static place = function(_cell) {
		board[_cell] = player;
		player = rules_opponent(player);
		outcome = rules_outcome(board);
	};

	static status = function() {
		var _alone = mode != MODE.TWO_PLAYERS;
		switch (outcome.winner) {
			case CELL.DRAW: return "Draw";
			case CELL.X: return _alone ? "You win" : "X wins";
			case CELL.O: return _alone ? "Computer wins" : "O wins";
		}
		if (player == CELL.X) return _alone ? "Your turn" : "X's turn";
		return _alone ? "Computer's turn" : "O's turn";
	};
}
