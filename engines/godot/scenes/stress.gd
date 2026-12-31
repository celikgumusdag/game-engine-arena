extends Control
## Adds moving, spinning marks until frames take too long. One Sprite2D per mark, no batching tricks.

var _settings: Dictionary = App.style.stress
var _meter: StressMeter
var _marks: Array[Sprite2D] = []
var _speeds := PackedVector2Array()
var _spins := PackedFloat32Array()
var _scores: Array[int] = []
var _rng := RandomNumberGenerator.new()
var _last_frame := 0
var _textures: Array[Texture2D] = [preload("res://shared/x.png"), preload("res://shared/o.png")]


func _ready() -> void:
	%Panel.add_theme_stylebox_override("panel", App.box("cell"))
	%Status.add_theme_font_size_override("font_size", int(App.style.text.button))
	%Back.pressed.connect(App.open.bind("menu"))
	_start_run()


func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and not App.is_benchmark:
		App.open("menu")


func _process(delta: float) -> void:
	_move(delta)
	if _meter.done:
		return
	# Measured here, because Godot smooths the delta it passes in.
	var now := Time.get_ticks_usec()
	_meter.add_frame((now - _last_frame) / 1000.0)
	_last_frame = now
	if _meter.done:
		_finish_run()
	elif _meter.count > _marks.size():
		_add_marks()


func _start_run() -> void:
	for mark in _marks:
		mark.queue_free()
	_marks.clear()
	_speeds.clear()
	_spins.clear()
	_rng.seed = _scores.size() + 1
	_meter = StressMeter.new(_settings)
	_last_frame = Time.get_ticks_usec()
	_add_marks()


func _add_marks() -> void:
	while _marks.size() < _meter.count:
		var mark := Sprite2D.new()
		mark.texture = _textures[_marks.size() % 2]
		mark.scale = Vector2.ONE * _settings.size / mark.texture.get_width()
		mark.position = Vector2(_rng.randf() * size.x, _rng.randf() * size.y)
		var speed := _rng.randf_range(_settings.speed[0], _settings.speed[1])
		_speeds.append(Vector2.from_angle(_rng.randf() * TAU) * speed)
		_spins.append(deg_to_rad(_rng.randf_range(_settings.spin[0], _settings.spin[1])))
		_marks.append(mark)
		%Marks.add_child(mark)
	%Status.text = "%d marks" % _marks.size()
	if _meter.fps:
		%Status.text += ", %d fps" % _meter.fps.back()


func _move(delta: float) -> void:
	for i in _marks.size():
		var mark := _marks[i]
		var place := mark.position + _speeds[i] * delta
		# Turn toward the inside instead of flipping, so that a mark never sticks to an edge.
		if place.x < 0.0:
			_speeds[i].x = absf(_speeds[i].x)
		elif place.x > size.x:
			_speeds[i].x = -absf(_speeds[i].x)
		if place.y < 0.0:
			_speeds[i].y = absf(_speeds[i].y)
		elif place.y > size.y:
			_speeds[i].y = -absf(_speeds[i].y)
		mark.position = place
		mark.rotation += _spins[i] * delta


func _finish_run() -> void:
	_scores.append(_meter.score)
	%Status.text = "Score: %d, %d fps at %d" % [_meter.score, _meter.fps.back(), _meter.count]
	if not App.is_benchmark:
		return
	if _scores.size() < _settings.runs:
		_start_run()
	else:
		App.save("stress", {engine = App.engine_version(), scores = _scores, counts = _meter.counts, fps = _meter.fps})
		get_tree().quit()
