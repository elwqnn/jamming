extends Control

const SettingsScript := preload("res://game/settings.gd")
const NAMES: Dictionary[StringName, String] = {&"flipper_left": "LEFT FLIPPER", &"flipper_right": "RIGHT FLIPPER", &"launch": "LAUNCH", &"reset_ball": "RESET BALL"}

signal closed

@export var key_width: float = 85.0
@export var empty_text: String = "-"
@export var waiting_text: String = "..."
@export var shake_on_text: String = "SCREEN SHAKE ON"
@export var shake_off_text: String = "SCREEN SHAKE OFF"
@export var pop_scale: float = 0.8
@export_range(0.0, 1.0, 0.01, "suffix:s") var pop_time: float = 0.3

var _buttons: Dictionary[StringName, Array] = {}
var _waiting: Button
var _waiting_action: StringName
var _waiting_slot: int = 0
var _labels: bool = DisplayServer.get_name() != "headless" and not OS.has_feature("web")
var _pop: Tween

@onready var _settings: SettingsScript = get_node(^"/root/Settings")
@onready var _box: Control = $Box
@onready var _keys: GridContainer = $Box/Keys
@onready var _sliders: Dictionary[StringName, HSlider] = {&"Music": $Box/Volumes/Music, &"SFX": $Box/Volumes/Sfx}
@onready var _reset: Button = $Box/Reset
@onready var _shake: Button = $Box/Shake
@onready var _back: Button = $Box/Back


func _ready() -> void:
	for action: StringName in SettingsScript.ACTIONS:
		var label := Label.new()
		label.text = NAMES[action]
		_keys.add_child(label)
		var row: Array[Button] = []
		for slot: int in SettingsScript.SLOTS:
			var button := Button.new()
			button.custom_minimum_size.x = key_width
			button.pressed.connect(_listen.bind(button, action, slot))
			_keys.add_child(button)
			row.append(button)
		_buttons[action] = row
	for bus: StringName in _sliders:
		_sliders[bus].value_changed.connect(_on_volume.bind(bus))
	_reset.pressed.connect(_settings.reset_keys)
	_shake.pressed.connect(_toggle_shake)
	_back.pressed.connect(close)
	_settings.changed.connect(_show)


func open() -> void:
	_waiting = null
	_show()
	show()
	_pop = Spring.pop(_box, _pop, Vector2.ONE * pop_scale, Vector2.ONE, pop_time).set_ignore_time_scale()
	(_buttons[SettingsScript.ACTIONS[0]][0] as Button).grab_focus()


func close() -> void:
	_waiting = null
	hide()
	closed.emit()


func _input(event: InputEvent) -> void:
	if not visible:
		return
	var key := event as InputEventKey
	if _waiting and key and key.pressed and not key.echo:
		get_viewport().set_input_as_handled()
		var action: StringName = _waiting_action
		_waiting = null
		_settings.bind(action, _waiting_slot, key.physical_keycode)
		_show()
	elif not _waiting and event.is_action_pressed(&"pause"):
		get_viewport().set_input_as_handled()
		close()


func _listen(button: Button, action: StringName, slot: int) -> void:
	_waiting = button
	_waiting_action = action
	_waiting_slot = slot
	_show()


func _toggle_shake() -> void:
	_settings.set_shake(not _settings.shake)


func _on_volume(value: float, bus: StringName) -> void:
	_settings.set_volume(bus, roundi(value))


func _show() -> void:
	for action: StringName in _buttons:
		for slot: int in SettingsScript.SLOTS:
			(_buttons[action][slot] as Button).text = _key_text(_settings.keys[action][slot])
	if _waiting:
		_waiting.text = waiting_text
	for bus: StringName in _sliders:
		_sliders[bus].set_value_no_signal(_settings.volumes[bus])
	_shake.text = shake_on_text if _settings.shake else shake_off_text


func _key_text(code: Key) -> String:
	if code == KEY_NONE:
		return empty_text
	var label: Key = DisplayServer.keyboard_get_label_from_physical(code) if _labels else code
	return OS.get_keycode_string(label if label != KEY_NONE else code).to_upper()
