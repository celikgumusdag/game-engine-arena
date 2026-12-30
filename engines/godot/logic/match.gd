class_name Match
extends RefCounted
## One game: whose turn it is and which moves are allowed. X starts, and the computer plays O.

enum Mode { TWO_PLAYERS, EASY, HARD }

signal changed(cell: int)
signal finished(outcome: Dictionary)

var mode: Mode
var board: PackedInt32Array
var player: int
var outcome: Dictionary

var _rng := RandomNumberGenerator.new()


func _init(new_mode: Mode) -> void:
	mode = new_mode
	restart()


func restart() -> void:
	board = PackedInt32Array()
	board.resize(9)
	player = Rules.X
	outcome = Rules.outcome(board)


func is_over() -> bool:
	return outcome.winner != Rules.EMPTY


func is_computer_turn() -> bool:
	return mode != Mode.TWO_PLAYERS and player == Rules.O and not is_over()


## A person's move. Returns false when it is not allowed.
func play(cell: int) -> bool:
	if is_over() or is_computer_turn() or cell < 0 or cell > 8 or board[cell] != Rules.EMPTY:
		return false
	_place(cell)
	return true


## The computer's move. Returns the cell, or -1 when it is not the computer's turn.
func play_computer() -> int:
	if not is_computer_turn():
		return -1
	var cell := Rules.easy_move(board, _rng) if mode == Mode.EASY else Rules.hard_move(board, player)
	_place(cell)
	return cell


func _place(cell: int) -> void:
	board[cell] = player
	player = Rules.opponent(player)
	outcome = Rules.outcome(board)
	changed.emit(cell)
	if is_over():
		finished.emit(outcome)
