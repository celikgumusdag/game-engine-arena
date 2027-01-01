/// Decides how many marks the stress test shows, from the time each frame takes.
/// @param {Struct} _settings
function StressMeter(_settings) constructor {
	count = _settings.start;
	passed = 0;
	done = false;
	elapsed = 0;
	/// The number of marks of every finished step, and the frames per second it reached.
	counts = [];
	fps_steps = [];
	growth = _settings.growth;
	/// Milliseconds left in which the scene may still be loading.
	warmup = _settings.warmup;
	step = _settings.step;
	limit = _settings.limit;
	/// A step that fails is repeated, because a hiccup of the computer is not the limit of the engine.
	tries = _settings.tries;
	failed = 0;
	frames = [];

	static add_frame = function(_ms) {
		if (done) return;
		if (warmup > 0) {
			warmup -= _ms;
			return;
		}
		array_push(frames, _ms);
		elapsed += _ms;
		if (elapsed < step) return;
		array_sort(frames, true);
		var _slowest_allowed = frames[ceil(array_length(frames) * 0.95) - 1];
		var _reached = round(array_length(frames) * 1000 / elapsed);
		frames = [];
		elapsed = 0;
		if (_slowest_allowed >= limit) {
			failed++;
			if (failed < tries) return;
			done = true;
		}
		array_push(counts, count);
		array_push(fps_steps, _reached);
		if (!done) {
			failed = 0;
			passed = count;
			count = ceil(count * growth);
		}
	};
}
