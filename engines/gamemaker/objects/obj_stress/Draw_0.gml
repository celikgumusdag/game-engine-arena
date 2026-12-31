draw_box(120, global.view_top + 16, 480, 72, "cell");
var _text = $"{instance_number(obj_mark)} marks";
if (array_length(meter.fps_steps) > 0) {
	var _fps = array_last(meter.fps_steps);
	_text = meter.done ? $"Score: {meter.passed}, {_fps} fps at {meter.count}" : $"{_text}, {_fps} fps";
}
draw_label(360, global.view_top + 52, _text, "button");
