extends Node
## Shared by all scenes: the look from shared/theme.json, the chosen mode and the measuring options.
##
## The measuring script sets these environment variables:
##   ARENA_MODE    ready: write ready.json once the menu is on screen
##                 stress: run the stress test, write stress.json and quit
##   ARENA_OUTPUT  the folder for those files

var style: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://shared/theme.json"))
var mode := Match.Mode.TWO_PLAYERS
var is_benchmark := OS.get_environment("ARENA_MODE") == "stress"
var medium: FontFile = preload("res://shared/Rubik-Medium.ttf")
var bold: FontFile = preload("res://shared/Rubik-Bold.ttf")


func _ready() -> void:
	get_tree().root.theme = _make_theme()
	if is_benchmark:
		open.call_deferred("stress")
	elif OS.get_environment("ARENA_MODE") == "ready":
		await RenderingServer.frame_post_draw
		save("ready", {engine = engine_version()})


func open(scene: String) -> void:
	get_tree().change_scene_to_file("res://scenes/%s.tscn" % scene)


func color(key: String) -> Color:
	return Color(style.colors[key])


func engine_version() -> String:
	var info := Engine.get_version_info()
	return "%d.%d" % [info.major, info.minor] + (".%d" % info.patch if info.patch else "")


func save(file: String, data: Dictionary) -> void:
	# Written under another name first, so that nobody reads half a file.
	var path := OS.get_environment("ARENA_OUTPUT").path_join(file + ".json")
	var output := FileAccess.open(path + ".tmp", FileAccess.WRITE)
	output.store_string(JSON.stringify(data))
	output.close()
	DirAccess.rename_absolute(path + ".tmp", path)


func box(key: String) -> StyleBoxFlat:
	var result := StyleBoxFlat.new()
	result.bg_color = color(key)
	result.set_corner_radius_all(int(style.board.radius))
	return result


func _make_theme() -> Theme:
	var theme := Theme.new()
	theme.default_font = medium
	theme.set_color("font_color", "Label", color("text"))
	theme.set_font_size("font_size", "Button", int(style.text.button))
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		theme.set_color(state, "Button", color("text"))
	theme.set_stylebox("normal", "Button", box("button"))
	for state in ["hover", "pressed", "hover_pressed"]:
		theme.set_stylebox(state, "Button", box("buttonHover"))
	var focus := box("text")
	focus.draw_center = false
	focus.set_border_width_all(3)
	theme.set_stylebox("focus", "Button", focus)
	return theme
