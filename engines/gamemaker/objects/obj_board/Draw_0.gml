draw_label(360, 47, game.status(), global.look.text.status);

for (var i = 0; i < 9; i++) {
	var _hovered = mouse_is_in(cell_x(i), cell_y(i), layout.cell, layout.cell);
	draw_box(cell_x(i), cell_y(i), layout.cell, layout.cell, _hovered ? "cellHover" : "cell");
	if (game.board[i] == CELL.NONE) continue;
	// Grows a little too far and comes back.
	var _left = 1 - min((current_time - placed_at[i]) / times.mark, 1);
	var _grown = 1 - 2.7 * power(_left, 3) + 1.7 * power(_left, 2);
	var _sprite = (game.board[i] == CELL.X) ? spr_x : spr_o;
	var _scale = max(_grown, 0) * layout.mark / sprite_get_width(_sprite);
	draw_sprite_ext(_sprite, 0, cell_x(i) + layout.cell / 2, cell_y(i) + layout.cell / 2, _scale, _scale, 0, c_white, 1);
}

if (game.outcome.line != undefined) {
	var _part = min((current_time - finished_at) / times.line, 1);
	var _from_x = cell_x(game.outcome.line[0]) + layout.cell / 2;
	var _from_y = cell_y(game.outcome.line[0]) + layout.cell / 2;
	var _to_x = lerp(_from_x, cell_x(game.outcome.line[2]) + layout.cell / 2, _part);
	var _to_y = lerp(_from_y, cell_y(game.outcome.line[2]) + layout.cell / 2, _part);
	var _color = look_color("line");
	draw_line_width_color(_from_x, _from_y, _to_x, _to_y, layout.line, _color, _color);
	draw_circle_color(_from_x, _from_y, layout.line / 2, _color, _color, false);
	draw_circle_color(_to_x, _to_y, layout.line / 2, _color, _color, false);
}
