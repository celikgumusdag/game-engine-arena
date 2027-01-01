class_name StressMeter
extends RefCounted
## Decides how many marks the stress test shows, from the time each frame takes.

var count: int
var score := 0
var done := false
## Milliseconds since the current step began.
var elapsed := 0.0
## The number of marks of every finished step, and the frames per second it reached.
var counts: Array[int] = []
var fps: Array[int] = []

var _growth: float
## Milliseconds left in which the scene may still be loading.
var _warmup: float
var _step: float
var _limit: float
## A step that fails is repeated, because a hiccup of the computer is not the limit of the engine.
var _tries: int
var _failed := 0
var _frames := PackedFloat32Array()


func _init(settings: Dictionary) -> void:
	count = int(settings.start)
	_growth = settings.growth
	_warmup = settings.warmup
	_step = settings.step
	_limit = settings.limit
	_tries = int(settings.tries)


func add_frame(ms: float) -> void:
	if done:
		return
	if _warmup > 0.0:
		_warmup -= ms
		return
	_frames.append(ms)
	elapsed += ms
	if elapsed < _step:
		return
	_frames.sort()
	var slowest_allowed := _frames[ceili(_frames.size() * 0.95) - 1]
	var reached := roundi(_frames.size() * 1000.0 / elapsed)
	_frames.clear()
	elapsed = 0.0
	if slowest_allowed >= _limit:
		_failed += 1
		if _failed < _tries:
			return
		done = true
	counts.append(count)
	fps.append(reached)
	if not done:
		_failed = 0
		score = count
		count = ceili(count * _growth)
