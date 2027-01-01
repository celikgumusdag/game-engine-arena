extends SceneTree
## Runs without a window: godot --headless --path engines/godot --script tests/run.gd

var failures := 0
var checks := 0


func _init() -> void:
	test_shared_cases()
	test_easy_move()
	test_match_refuses_moves()
	test_match_win_on_last_square()
	test_match_against_computer()
	test_match_restart()
	test_stress_steps()
	test_stress_limit()
	test_stress_tries()
	test_stress_warmup()
	print("%d checks, %d failed" % [checks, failures])
	quit(1 if failures else 0)


func check(actual: Variant, expected: Variant, what: String) -> void:
	checks += 1
	if actual != expected:
		failures += 1
		printerr("%s: expected %s, got %s" % [what, expected, actual])


func to_board(text: String) -> PackedInt32Array:
	var board := PackedInt32Array()
	for character in text:
		board.append(int(character))
	return board


func test_shared_cases() -> void:
	var cases: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://shared/rules-cases.json"))
	for entry: Dictionary in cases.outcomes:
		var outcome := Rules.outcome(to_board(entry.board))
		check(outcome.winner, int(entry.winner), "Winner of " + entry.board)
		var line := PackedInt32Array(entry.line if entry.line else [])
		check(outcome.line, line, "Line of " + entry.board)
	for entry: Dictionary in cases.hard:
		check(Rules.hard_move(to_board(entry.board), int(entry.player)), int(entry.move), "Hard on " + entry.board)


func test_easy_move() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	var seen := {}
	for i in 100:
		seen[Rules.easy_move(to_board("120120120"), rng)] = true
	var moves := seen.keys()
	moves.sort()
	check(moves, [2, 5, 8], "Easy uses every free square and no other")


func test_match_refuses_moves() -> void:
	var game := Match.new(Match.Mode.TWO_PLAYERS)
	check(game.play(0), true, "First move")
	check(game.play(0), false, "Taken square")
	check(game.play(9), false, "Square outside the board")
	check(game.play(-1), false, "Negative square")
	check(game.board, to_board("100000000"), "Refused moves change nothing")
	for cell in [3, 1, 4, 2]:
		game.play(cell)
	check(game.outcome.winner, Rules.X, "X wins")
	check(game.play(8), false, "Move after the end")


func test_match_win_on_last_square() -> void:
	var game := Match.new(Match.Mode.TWO_PLAYERS)
	for cell in [0, 1, 2, 3, 4, 6, 5, 7, 8]:
		check(game.play(cell), true, "Move on %d" % cell)
	check(game.outcome.winner, Rules.X, "Win on the ninth move is not a draw")


func test_match_against_computer() -> void:
	var game := Match.new(Match.Mode.HARD)
	check(game.is_computer_turn(), false, "The player starts")
	check(game.play_computer(), -1, "The computer waits for its turn")
	game.play(0)
	check(game.is_computer_turn(), true, "Then it is the computer's turn")
	check(game.play(1), false, "No input on the computer's turn")
	check(game.play_computer(), 4, "Hard answers a corner with the centre")
	check(game.is_computer_turn(), false, "Back to the player")


func test_match_restart() -> void:
	var game := Match.new(Match.Mode.EASY)
	game.play(0)
	game.restart()
	check(game.board, to_board("000000000"), "Empty board")
	check(game.player, Rules.X, "X starts again")


func feed(meter: StressMeter, ms: float) -> void:
	var before := meter.elapsed
	while not meter.done:
		meter.add_frame(ms)
		if meter.elapsed <= before:
			return
		before = meter.elapsed


func test_stress_steps() -> void:
	var meter := StressMeter.new({start = 100, growth = 1.25, warmup = 0, step = 2000, limit = 20, tries = 1})
	check(meter.count, 100, "Starts with 100")
	feed(meter, 16.0)
	check([meter.count, meter.score], [125, 100], "One step passed")
	feed(meter, 16.0)
	check([meter.count, meter.score], [157, 125], "Growth is rounded up")
	feed(meter, 25.0)
	check([meter.done, meter.score], [true, 125], "The last passed step is the score")
	check([meter.counts, meter.fps.back()], [[100, 125, 157], 40], "Frames per second of a step")


func test_stress_limit() -> void:
	var slow := StressMeter.new({start = 100, growth = 1.25, warmup = 0, step = 2000, limit = 20, tries = 1})
	feed(slow, 20.0)
	check([slow.done, slow.score], [true, 0], "Exactly the limit fails, and a failed first step scores 0")
	var hiccup := StressMeter.new({start = 100, growth = 1.25, warmup = 0, step = 2000, limit = 20, tries = 1})
	for i in 3:
		hiccup.add_frame(40.0)
	feed(hiccup, 16.0)
	check(hiccup.score, 100, "A few slow frames in a step are allowed")


func test_stress_tries() -> void:
	var meter := StressMeter.new({start = 100, growth = 1.25, warmup = 0, step = 2000, limit = 20, tries = 3})
	feed(meter, 25.0)
	feed(meter, 25.0)
	check([meter.done, meter.counts], [false, []], "A failed step is repeated")
	feed(meter, 16.0)
	check([meter.score, meter.counts], [100, [100]], "A repeated step can still pass")
	for i in 3:
		feed(meter, 25.0)
	check([meter.done, meter.score, meter.counts], [true, 100, [100, 125]], "The third failure ends the run")


func test_stress_warmup() -> void:
	var meter := StressMeter.new({start = 100, growth = 1.25, warmup = 1000, step = 2000, limit = 20, tries = 1})
	for i in 5:
		meter.add_frame(200.0)
	check([meter.done, meter.elapsed], [false, 0.0], "Slow frames while starting do not count")
	feed(meter, 16.0)
	check(meter.score, 100, "Measuring starts after the warm-up")
