var _play = function(_mode) {
	return method({ mode: _mode }, function() {
		global.mode = mode;
		room_goto(rm_game);
	});
};
add_button(180, 250, 360, 76, "Two players", _play(MODE.TWO_PLAYERS));
add_button(180, 342, 360, 76, "Easy", _play(MODE.EASY));
add_button(180, 434, 360, 76, "Hard", _play(MODE.HARD));
add_button(180, 556, 360, 76, "Stress test", function() { room_goto(rm_stress); });
