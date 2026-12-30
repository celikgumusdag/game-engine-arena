extends Control


func _ready() -> void:
	%Title.add_theme_font_override("font", App.bold)
	%Title.add_theme_font_size_override("font_size", int(App.style.text.title))
	%Version.text = "Godot " + App.engine_version()
	%Version.add_theme_font_size_override("font_size", int(App.style.text.small))
	%Version.add_theme_color_override("font_color", App.color("muted"))
	%TwoPlayers.pressed.connect(_play.bind(Match.Mode.TWO_PLAYERS))
	%Easy.pressed.connect(_play.bind(Match.Mode.EASY))
	%Hard.pressed.connect(_play.bind(Match.Mode.HARD))
	%Stress.pressed.connect(App.open.bind("stress"))


func _play(mode: Match.Mode) -> void:
	App.mode = mode
	App.open("game")
