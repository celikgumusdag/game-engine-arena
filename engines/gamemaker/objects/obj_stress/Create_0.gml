/// Adds moving, spinning marks until frames take too long. Every mark is an instance of its own.
is_benchmark = bench_mode() == "stress";
scores = [];

add_marks = function() {
	while (instance_number(obj_mark) < meter.count) instance_create_depth(0, 0, depth + 1, obj_mark);
};

start_run = function() {
	with (obj_mark) instance_destroy();
	random_set_seed(array_length(scores) + 1);
	meter = new StressMeter(global.look.stress);
	last_frame = get_timer();
	add_marks();
};
start_run();

if (!is_benchmark) add_button(234, 632, 252, 64, "Menu", function() { room_goto(rm_menu); });
