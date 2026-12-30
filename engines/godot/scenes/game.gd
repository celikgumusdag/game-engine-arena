extends Control
## The board. Match holds the rules; this scene shows them and passes on what is pressed.

const MARKS := {
	Rules.X: preload("res://shared/x.png"),
	Rules.O: preload("res://shared/o.png"),
}

var _match := Match.new(App.mode)
var _cells: Array[Button] = []
var _layout: Dictionary = App.style.board
var _time: Dictionary = App.style.time
## Counts games, so that a computer move that was still waiting is dropped after a restart.
var _round := 0


func _ready() -> void:
	%Status.add_theme_font_size_override("font_size", int(App.style.text.status))
	%Line.default_color = App.color("line")
	%Line.width = _layout.line
	%Back.pressed.connect(App.open.bind("menu"))
	%Again.pressed.connect(_restart)
	for cell in 9:
		_cells.append(_make_cell(cell))
	_match.changed.connect(_show_mark)
	_match.finished.connect(_show_outcome)
	_restart()


func _unhandled_key_input(event: InputEvent) -> void:
	if not event.is_pressed() or event.is_echo():
		return
	var key: int = event.keycode
	if key == KEY_ESCAPE:
		App.open("menu")
	elif key >= KEY_1 and key <= KEY_9:
		_press(key - KEY_1)
	elif key >= KEY_KP_1 and key <= KEY_KP_9:
		_press(key - KEY_KP_1)


func _make_cell(cell: int) -> Button:
	var button := Button.new()
	var pitch: float = _layout.cell + _layout.gap
	button.position = Vector2(_layout.x + cell % 3 * pitch, _layout.y + floori(cell / 3.0) * pitch)
	button.size = Vector2.ONE * _layout.cell
	button.add_theme_stylebox_override("normal", App.box("cell"))
	button.add_theme_stylebox_override("hover", App.box("cellHover"))
	button.add_theme_stylebox_override("pressed", App.box("cellHover"))
	button.pressed.connect(_press.bind(cell))
	%Board.add_child(button)
	return button


func _restart() -> void:
	_round += 1
	_match.restart()
	%Line.clear_points()
	for button in _cells:
		for mark in button.get_children():
			mark.queue_free()
	_show_turn()


func _press(cell: int) -> void:
	if not _match.play(cell):
		return
	if _match.is_computer_turn():
		var this_round := _round
		await get_tree().create_timer(_time.computer / 1000.0).timeout
		if this_round == _round:
			_match.play_computer()


func _show_mark(cell: int) -> void:
	var mark := TextureRect.new()
	mark.texture = MARKS[_match.board[cell]]
	mark.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	mark.mouse_filter = MOUSE_FILTER_IGNORE
	mark.size = Vector2.ONE * _layout.mark
	mark.position = Vector2.ONE * (_layout.cell - _layout.mark) / 2.0
	mark.pivot_offset = mark.size / 2.0
	mark.scale = Vector2.ZERO
	_cells[cell].add_child(mark)
	mark.create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK) \
			.tween_property(mark, "scale", Vector2.ONE, _time.mark / 1000.0)
	_show_turn()


func _show_turn() -> void:
	if _match.mode == Match.Mode.TWO_PLAYERS:
		%Status.text = "X's turn" if _match.player == Rules.X else "O's turn"
	else:
		%Status.text = "Your turn" if _match.player == Rules.X else "Computer's turn"


func _show_outcome(outcome: Dictionary) -> void:
	if outcome.winner == Rules.DRAW:
		%Status.text = "Draw"
		return
	if _match.mode == Match.Mode.TWO_PLAYERS:
		%Status.text = "X wins" if outcome.winner == Rules.X else "O wins"
	else:
		%Status.text = "You win" if outcome.winner == Rules.X else "Computer wins"
	var from := _center(outcome.line[0])
	var to := _center(outcome.line[2])
	%Line.points = PackedVector2Array([from, from])
	%Line.create_tween().tween_method(
		func(end: Vector2) -> void: %Line.set_point_position(1, end),
		from, to, _time.line / 1000.0)


func _center(cell: int) -> Vector2:
	return _cells[cell].position + _cells[cell].size / 2.0
