extends Node

signal changed

const ACTIONS: Array[StringName] = [&"flipper_left", &"flipper_right", &"launch", &"reset_ball"]
const BUSES: Array[StringName] = [&"Music", &"SFX"]
const SLOTS: int = 2
const MAX_VOLUME: int = 100
const DEFAULT_VOLUME: int = 50

var path: String = "user://settings.cfg"
var keys: Dictionary[StringName, Array] = {}
var volumes: Dictionary[StringName, int] = {}
var shake: bool = true


func _ready() -> void:
	load_file()


func load_file() -> void:
	_default_keys()
	for bus: StringName in BUSES:
		volumes[bus] = DEFAULT_VOLUME
	shake = true
	var file := ConfigFile.new()
	if file.load(path) == OK:
		for action: StringName in ACTIONS:
			var codes: Variant = file.get_value("keys", action, false)
			if _valid_keys(codes):
				keys[action] = (codes as Array).duplicate()
		for bus: StringName in BUSES:
			var volume: Variant = file.get_value("volume", bus, -1)
			if volume is int and volume >= 0 and volume <= MAX_VOLUME:
				volumes[bus] = volume
		var value: Variant = file.get_value("effects", "shake", true)
		if value is bool:
			shake = value
	var used: Array = []
	for action: StringName in ACTIONS:
		var codes: Array = keys[action]
		for i: int in SLOTS:
			if codes[i] in used:
				codes[i] = KEY_NONE
			elif codes[i] != KEY_NONE:
				used.append(codes[i])
	_apply()


func save_file() -> void:
	var file := ConfigFile.new()
	for action: StringName in ACTIONS:
		file.set_value("keys", action, keys[action])
	for bus: StringName in BUSES:
		file.set_value("volume", bus, volumes[bus])
	file.set_value("effects", "shake", shake)
	file.save(path)


func bind(action: StringName, slot: int, code: Key) -> void:
	if code == KEY_NONE or code == KEY_ESCAPE or keys[action][slot] == code:
		return
	for codes: Array in keys.values():
		for i: int in SLOTS:
			if codes[i] == code:
				codes[i] = KEY_NONE
	keys[action][slot] = code
	_changed()


func set_volume(bus: StringName, volume: int) -> void:
	volumes[bus] = clampi(volume, 0, MAX_VOLUME)
	_changed()


func set_shake(value: bool) -> void:
	shake = value
	_changed()


func reset_keys() -> void:
	_default_keys()
	_changed()


func _default_keys() -> void:
	for action: StringName in ACTIONS:
		var codes: Array = []
		codes.resize(SLOTS)
		codes.fill(KEY_NONE)
		var events: Array = ProjectSettings.get_setting("input/" + action)["events"]
		for i: int in mini(events.size(), SLOTS):
			codes[i] = (events[i] as InputEventKey).physical_keycode
		keys[action] = codes


func _valid_keys(codes: Variant) -> bool:
	if not codes is Array or (codes as Array).size() != SLOTS:
		return false
	var seen: Array = []
	for code: Variant in codes:
		if not code is int or code < 0 or code == KEY_ESCAPE or (code != KEY_NONE and code in seen):
			return false
		seen.append(code)
	return true


func _changed() -> void:
	_apply()
	save_file()
	changed.emit()


func _apply() -> void:
	for action: StringName in ACTIONS:
		InputMap.action_erase_events(action)
		for code: int in keys[action]:
			if code != KEY_NONE:
				var event := InputEventKey.new()
				event.physical_keycode = code as Key
				InputMap.action_add_event(action, event)
	for bus: StringName in BUSES:
		var index: int = AudioServer.get_bus_index(bus)
		AudioServer.set_bus_volume_linear(index, volumes[bus] / float(MAX_VOLUME))
		AudioServer.set_bus_mute(index, volumes[bus] == 0)
