/// Lives as long as the game: loads the look, keeps the view in shape and opens the first room.
persistent = true;
randomize();
game_set_speed(60, gamespeed_fps);
look_load();
global.mode = MODE.TWO_PLAYERS;
window_width = 0;
window_height = 0;

if (RUN_TESTS) {
	tests_run();
	game_end();
} else if (bench_mode() == "stress") {
	room_goto(rm_stress);
} else if (bench_mode() == "ready") {
	// The menu is on screen once the first frame has been drawn.
	call_later(2, time_source_units_frames, function() { bench_save("ready", {}); });
}

/// Shows the 720x720 square in the middle, as large as the window allows.
fit_view = function() {
	var _scale = min(window_width, window_height) / global.look.block;
	global.view_width = window_width / _scale;
	global.view_height = window_height / _scale;
	global.view_left = (global.look.block - global.view_width) / 2;
	global.view_top = (global.look.block - global.view_height) / 2;
	view_enabled = true;
	view_visible[0] = true;
	view_wport[0] = window_width;
	view_hport[0] = window_height;
	camera_set_view_size(view_camera[0], global.view_width, global.view_height);
	camera_set_view_pos(view_camera[0], global.view_left, global.view_top);
	look_make_fonts(_scale);
	surface_resize(application_surface, window_width, window_height);
};

look_at_window = function() {
	var _in_browser = os_type == os_gxgames || os_browser != browser_not_a_browser;
	var _width = _in_browser ? browser_width : window_get_width();
	var _height = _in_browser ? browser_height : window_get_height();
	if (_width <= 0 || _height <= 0) return;
	if (_width == window_width && _height == window_height) return;
	window_width = _width;
	window_height = _height;
	if (_in_browser) window_set_size(_width, _height);
	fit_view();
};
window_set_size(global.look.window[0], global.look.window[1]);
window_width = global.look.window[0];
window_height = global.look.window[1];
fit_view();
