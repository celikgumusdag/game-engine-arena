/// The look from theme.json, and drawing with it. Rooms use the 720x720 square as their coordinates.

/// @param {String} _name An included file
function read_json(_name) {
	var _buffer = buffer_load(_name);
	var _text = buffer_read(_buffer, buffer_text);
	buffer_delete(_buffer);
	return json_parse(_text);
}

function look_load() {
	global.look = read_json("theme.json");
	// One large size per weight. As distance fields they stay sharp when drawn smaller.
	#macro FONT_POINTS 36
	global.font_medium = font_add("Rubik-Medium.ttf", FONT_POINTS, false, false, 32, 127);
	global.font_bold = font_add("Rubik-Bold.ttf", FONT_POINTS, false, false, 32, 127);
	font_enable_sdf(global.font_medium, true);
	font_enable_sdf(global.font_bold, true);

	var _slice = sprite_nineslice_create();
	_slice.enabled = true;
	_slice.left = global.look.board.radius;
	_slice.right = global.look.board.radius;
	_slice.top = global.look.board.radius;
	_slice.bottom = global.look.board.radius;
	sprite_set_nineslice(spr_box, _slice);
}

/// @param {String} _name A color in theme.json
function look_color(_name) {
	var _number = real("0x" + string_delete(global.look.colors[$ _name], 1, 1));
	// GameMaker keeps red and blue the other way around.
	return make_color_rgb(_number >> 16, (_number >> 8) & 255, _number & 255);
}

function draw_box(_x, _y, _width, _height, _color) {
	draw_sprite_stretched_ext(spr_box, 0, _x, _y, _width, _height, look_color(_color), 1);
}

/// Text around its middle. The size is in pixels, like in theme.json.
function draw_label(_x, _y, _text, _size, _color = "text", _font = global.font_medium) {
	var _scale = _size / (FONT_POINTS * 96 / 72);
	draw_set_font(_font);
	draw_set_halign(fa_center);
	draw_set_valign(fa_middle);
	draw_text_transformed_color(_x, _y, _text, _scale, _scale, 0,
		look_color(_color), look_color(_color), look_color(_color), look_color(_color), 1);
}

function add_button(_x, _y, _width, _height, _label, _action) {
	return instance_create_layer(_x, _y, "Instances", obj_button, {
		width: _width,
		height: _height,
		label: _label,
		action: _action,
	});
}

function mouse_is_in(_x, _y, _width, _height) {
	return point_in_rectangle(mouse_x, mouse_y, _x, _y, _x + _width, _y + _height);
}
