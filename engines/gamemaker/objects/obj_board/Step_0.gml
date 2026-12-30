if (keyboard_check_pressed(vk_escape)) room_goto(rm_menu);
for (var i = 0; i < 9; i++) {
	var _clicked = mouse_check_button_pressed(mb_left) && mouse_is_in(cell_x(i), cell_y(i), layout.cell, layout.cell);
	if (_clicked || keyboard_check_pressed(ord("1") + i)) press(i);
}
