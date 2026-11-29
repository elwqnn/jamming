extends Control

const FadeScript := preload("res://ui/fade.gd")
const SettingsPanelScript := preload("res://ui/settings.gd")
const MENU: String = "res://ui/menu.tscn"

@export var end_screen: Control
@export var pop_scale: float = 0.8
@export_range(0.0, 1.0, 0.01, "suffix:s") var pop_time: float = 0.3

var _last_focus: Control
var _pop: Tween

@onready var _fade: FadeScript = get_node(^"/root/Fade")
@onready var _box: Control = $Panel/Box
@onready var _resume: Button = $Panel/Box/Resume
@onready var _settings_button: Button = $Panel/Box/Settings
@onready var _menu: Button = $Panel/Box/Menu
@onready var _settings: SettingsPanelScript = $Settings


func _ready() -> void:
	_resume.pressed.connect(resume)
	_settings_button.pressed.connect(_settings.open)
	_settings.closed.connect(_settings_button.grab_focus)
	_menu.pressed.connect(_fade.change_scene.bind(MENU))


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed(&"pause"):
		return
	get_viewport().set_input_as_handled()
	if visible:
		resume()
	elif not end_screen.visible:
		open()


func open() -> void:
	_last_focus = get_viewport().gui_get_focus_owner()
	get_tree().paused = true
	show()
	_pop = Spring.pop(_box, _pop, Vector2.ONE * pop_scale, Vector2.ONE, pop_time).set_ignore_time_scale()
	_resume.grab_focus()


func resume() -> void:
	hide()
	get_tree().paused = false
	if is_instance_valid(_last_focus) and _last_focus.is_visible_in_tree():
		_last_focus.grab_focus()
