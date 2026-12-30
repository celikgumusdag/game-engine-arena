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
	global.fonts = {};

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

/// Makes the fonts again for the size at which they are shown, so that text stays sharp.
/// @param {Real} _scale Screen pixels per pixel of the look
function look_make_fonts(_scale) {
	static _made_for = 0;
	if (_scale == _made_for) return;
	_made_for = _scale;
	global.text_scale = 1 / _scale;
	struct_foreach(global.look.text, function(_name, _pixels) {
		if (struct_exists(global.fonts, _name)) font_delete(global.fonts[$ _name]);
		var _file = (_name == "title") ? "Rubik-Bold.ttf" : "Rubik-Medium.ttf";
		// GameMaker counts font sizes in points.
		global.fonts[$ _name] = font_add(_file, _pixels / global.text_scale * 72 / 96, false, false, 32, 127);
	});
}

/// Text around its middle, in one of the sizes of theme.json.
/// @param {String} _size title, status, button or small
function draw_label(_x, _y, _text, _size, _color = "text") {
	draw_set_font(global.fonts[$ _size]);
	draw_set_halign(fa_center);
	draw_set_valign(fa_middle);
	draw_set_color(look_color(_color));
	draw_text_transformed(_x, _y, _text, global.text_scale, global.text_scale, 0);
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
