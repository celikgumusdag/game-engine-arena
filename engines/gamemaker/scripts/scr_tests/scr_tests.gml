/// The tests run when the game is built with the Test configuration. They write to the debug output.
#macro RUN_TESTS false
#macro Test:RUN_TESTS true

function tests_run() {
	global.checks = 0;
	global.failures = 0;
	test_shared_cases();
	test_easy();
	test_match();
	test_stress();
	show_debug_message($"TESTS {global.checks} checks, {global.failures} failed");
}

function check(_actual, _expected, _what) {
	global.checks++;
	// As text, because 1 and 1.0 are the same here.
	if (string(_actual) != string(_expected)) {
		global.failures++;
		show_debug_message($"TEST FAILED {_what}: expected {_expected}, got {_actual}");
	}
}

function to_board(_text) {
	var _board = array_create(9);
	for (var i = 0; i < 9; i++) _board[i] = real(string_char_at(_text, i + 1));
	return _board;
}

function test_shared_cases() {
	var _cases = read_json("rules-cases.json");
	array_foreach(_cases.outcomes, function(_case) {
		var _outcome = rules_outcome(to_board(_case.board));
		check(_outcome.winner, _case.winner, "Winner of " + _case.board);
		check(_outcome.line ?? "none", is_array(_case.line) ? _case.line : "none", "Line of " + _case.board);
	});
	array_foreach(_cases.hard, function(_case) {
		check(rules_hard_move(to_board(_case.board), _case.player), _case.move, "Hard on " + _case.board);
	});
}

function test_easy() {
	var _seen = array_create(9, 0);
	repeat (200) _seen[rules_easy_move(to_board("120120120"))] = 1;
	check(_seen, [0, 0, 1, 0, 0, 1, 0, 0, 1], "Easy uses every free cell and no other");
}

function test_match() {
	var _match = new Match(MODE.TWO_PLAYERS);
	check(_match.play(0), true, "First move");
	check(_match.play(0), false, "Taken cell");
	check(_match.play(9), false, "Cell outside the board");
	check(_match.board, to_board("100000000"), "Refused moves change nothing");
	array_foreach([3, 1, 4, 2], method({ game: _match }, function(_cell) { game.play(_cell); }));
	check(_match.status(), "X wins", "X wins");
	check(_match.play(8), false, "Move after the end");

	_match = new Match(MODE.TWO_PLAYERS);
	array_foreach([0, 1, 2, 3, 4, 6, 5, 7, 8], method({ game: _match }, function(_cell) { game.play(_cell); }));
	check(_match.outcome.winner, CELL.X, "A win on the last cell is not a draw");

	_match = new Match(MODE.HARD);
	check(_match.play_computer(), -1, "The computer waits for its turn");
	_match.play(0);
	check(_match.play(1), false, "No input on the computer's turn");
	check(_match.play_computer(), 4, "Hard answers a corner with the centre");
	_match.restart();
	check(_match.board, to_board("000000000"), "Empty board after a restart");
}

function test_stress() {
	static _feed = function(_meter, _ms) {
		var _before = -1;
		while (!_meter.done && _meter.elapsed > _before) {
			_before = _meter.elapsed;
			_meter.add_frame(_ms);
		}
	};
	var _settings = { start: 100, growth: 1.25, warmup: 0, step: 2000, limit: 20, tries: 1 };
	var _meter = new StressMeter(_settings);
	_feed(_meter, 16);
	check([_meter.count, _meter.passed], [125, 100], "One step passed");
	_feed(_meter, 16);
	check([_meter.count, _meter.passed], [157, 125], "Growth is rounded up");
	_feed(_meter, 25);
	check([_meter.done, _meter.passed], [true, 125], "The last passed step is the score");
	check([_meter.counts[2], _meter.fps_steps[2]], [157, 40], "Frames per second of a step");
	_meter = new StressMeter(_settings);
	_feed(_meter, 20);
	check([_meter.done, _meter.passed], [true, 0], "A failed first step scores 0");
	_settings.tries = 3;
	_meter = new StressMeter(_settings);
	repeat (2) _feed(_meter, 25);
	check([_meter.done, array_length(_meter.counts)], [false, 0], "A failed step is repeated");
	_feed(_meter, 16);
	repeat (3) _feed(_meter, 25);
	check([_meter.done, _meter.passed, array_length(_meter.counts)], [true, 100, 2], "The third failure ends the run");
	_settings.warmup = 1000;
	_meter = new StressMeter(_settings);
	repeat (5) _meter.add_frame(200);
	check([_meter.done, _meter.elapsed], [false, 0], "Slow frames while starting do not count");
}
