extends Control

const RunScript := preload("res://game/run.gd")
const FadeScript := preload("res://ui/fade.gd")
const SettingsPanelScript := preload("res://ui/settings.gd")
const GAME: String = "res://game/game.tscn"

@onready var _run: RunScript = get_node(^"/root/Run")
@onready var _fade: FadeScript = get_node(^"/root/Fade")
@onready var _play: Button = $Box/Play
@onready var _settings_button: Button = $Box/Settings
@onready var _quit: Button = $Box/Quit
@onready var _settings: SettingsPanelScript = $Settings


func _ready() -> void:
	_play.pressed.connect(_on_play)
	_settings_button.pressed.connect(_settings.open)
	_settings.closed.connect(_settings_button.grab_focus)
	_quit.pressed.connect(get_tree().quit)
	_play.grab_focus()


func _on_play() -> void:
	if _fade.busy:
		return
	_run.new_run()
	_fade.change_scene(GAME)
