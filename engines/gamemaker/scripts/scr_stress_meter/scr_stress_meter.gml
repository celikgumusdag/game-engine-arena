/// Decides how many marks the stress test shows, from the time each frame takes.
/// @param {Struct} _settings
function StressMeter(_settings) constructor {
	count = _settings.start;
	passed = 0;
	done = false;
	elapsed = 0;
	growth = _settings.growth;
	/// Milliseconds left in which the scene may still be loading.
	warmup = _settings.warmup;
	step = _settings.step;
	limit = _settings.limit;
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
		frames = [];
		elapsed = 0;
		if (_slowest_allowed >= limit) {
			done = true;
		} else {
			passed = count;
			count = ceil(count * growth);
		}
	};
}
