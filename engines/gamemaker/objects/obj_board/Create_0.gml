/// The board. Match holds the rules; this object shows them and passes on what is pressed.
game = new Match(global.mode);
layout = global.look.board;
times = global.look.time;
/// When each mark and the line appeared, in milliseconds.
placed_at = array_create(9, 0);
finished_at = 0;

cell_x = function(_cell) { return layout.x + (_cell mod 3) * (layout.cell + layout.gap); };
cell_y = function(_cell) { return layout.y + (_cell div 3) * (layout.cell + layout.gap); };

show_move = function(_cell) {
	placed_at[_cell] = current_time;
	if (game.is_over()) finished_at = current_time;
};

press = function(_cell) {
	if (!game.play(_cell)) return;
	show_move(_cell);
	if (game.is_computer_turn()) alarm[0] = round(times.computer / 1000 * game_get_speed(gamespeed_fps));
};

add_button(100, 632, 252, 64, "Menu", function() { room_goto(rm_menu); });
add_button(368, 632, 252, 64, "Play again", function() {
	alarm[0] = -1;
	game.restart();
});
