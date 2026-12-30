/// One mark of the stress test. It starts somewhere in view, with its own speed and spin.
var _settings = global.look.stress;
sprite_index = (instance_number(obj_mark) mod 2 == 1) ? spr_x : spr_o;
image_xscale = _settings.size / sprite_width;
image_yscale = image_xscale;
x = global.view_left + random(global.view_width);
y = global.view_top + random(global.view_height);
var _speed = random_range(_settings.speed[0], _settings.speed[1]);
var _direction = random(360);
// Per second. GameMaker's own hspeed and vspeed are per step.
speed_x = lengthdir_x(_speed, _direction);
speed_y = lengthdir_y(_speed, _direction);
spin = random_range(_settings.spin[0], _settings.spin[1]);
