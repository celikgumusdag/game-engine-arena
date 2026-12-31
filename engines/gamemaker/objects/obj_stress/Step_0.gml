if (keyboard_check_pressed(vk_escape) && !is_benchmark) room_goto(rm_menu);
if (meter.done) exit;

// The whole frame, from one step to the next.
var _now = get_timer();
meter.add_frame((_now - last_frame) / 1000);
last_frame = _now;

if (!meter.done) {
	add_marks();
	exit;
}
array_push(scores, meter.passed);
if (!is_benchmark) exit;
if (array_length(scores) < global.look.stress.runs) {
	start_run();
} else {
	bench_save("stress", { scores: scores, counts: meter.counts, fps: meter.fps_steps });
	game_end();
}
