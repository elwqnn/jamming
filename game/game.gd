extends Node2D

const RunScript := preload("res://game/run.gd")
const TableScript := preload("res://game/table.gd")
const StageMapScript := preload("res://ui/stage_map.gd")
const ShopScript := preload("res://ui/shop.gd")
const FlipperSelectScript := preload("res://ui/flipper_select.gd")
const EndScreenScript := preload("res://ui/end_screen.gd")
const FadeScript := preload("res://ui/fade.gd")
const SettingsScript := preload("res://game/settings.gd")
const MENU: String = "res://ui/menu.tscn"

@export var pan_time: float = 0.5
@export var pan_distance: float = 150.0
@export var banner_time: float = 1.5
@export var banner_scale: float = 0.5
@export_range(0.0, 1.0, 0.01, "suffix:s") var banner_pop_time: float = 0.4
@export var shake_strength: int = 1
@export_range(0.0, 1.0, 0.01, "suffix:s") var shake_time: float = 0.1

var _tween: Tween
var _banner_tween: Tween
var _shake_left: float = 0.0
var _rng := RandomNumberGenerator.new()

@onready var _run: RunScript = get_node(^"/root/Run")
@onready var _fade: FadeScript = get_node(^"/root/Fade")
@onready var _settings: SettingsScript = get_node(^"/root/Settings")
@onready var _table: TableScript = $Table
@onready var _camera: Camera2D = $Camera2D
@onready var _side: Control = $UI/Side
@onready var _map: StageMapScript = $UI/Side/StageMap
@onready var _shop: ShopScript = $UI/Side/Shop
@onready var _select: FlipperSelectScript = $UI/Side/FlipperSelect
@onready var _banner: Label = $UI/Banner
@onready var _end: EndScreenScript = $UI/EndScreen
@onready var _drop: Control = $UI/BoardDrop


func _ready() -> void:
	_table.launch_enabled = false
	_table.round_ended.connect(_on_round_ended)
	_settings.changed.connect(_on_settings_changed)
	_map.play_pressed.connect(_on_play)
	_shop.next_pressed.connect(_on_next)
	_select.picked.connect(_show_panel.bind(_map))
	_end.retry_pressed.connect(_on_retry)
	_end.menu_pressed.connect(_fade.change_scene.bind(MENU))
	_end.endless_pressed.connect(_on_endless)
	_drop.set_drag_forwarding(Callable(), _can_drop, _drop_bumper)
	_shop.has_room = _table.has_room
	for node: Node in _table.get_children():
		if node is Bumper:
			(node as Bumper).hit.connect(_on_bumper_hit)
	_camera.position.x = pan_distance
	_side.position.x = _side_x(true)
	_show_panel(_select)


func _notification(what: int) -> void:
	if what != NOTIFICATION_DRAG_BEGIN and what != NOTIFICATION_DRAG_END or not is_node_ready():
		return
	var on: bool = what == NOTIFICATION_DRAG_BEGIN and _is_bumper(get_viewport().gui_get_drag_data())
	_drop.mouse_filter = Control.MOUSE_FILTER_STOP if on else Control.MOUSE_FILTER_IGNORE
	_table.show_dead_zones(on)


func _is_bumper(data: Variant) -> bool:
	return data is Dictionary and (data as Dictionary).has("bumper")


func _world(at: Vector2) -> Vector2:
	return (get_viewport().get_canvas_transform().affine_inverse() * (_drop.get_global_rect().position + at)).round()


func _can_drop(at: Vector2, data: Variant) -> bool:
	return _is_bumper(data) and _table.can_place(_world(at))


func _drop_bumper(at: Vector2, data: Variant) -> void:
	if not _can_drop(at, data):
		return
	var bumper: Bumper = _table.place_bumper(data["bumper"], _world(at))
	if not (data["take"] as Callable).call():
		_table.placed.erase(bumper)
		bumper.free()
		return
	bumper.hit.connect(_on_bumper_hit)


func _process(delta: float) -> void:
	if _shake_left <= 0.0:
		return
	_shake_left -= delta
	_shake_step()


func _on_bumper_hit(_ball: Ball) -> void:
	if not _settings.shake or shake_strength <= 0:
		return
	_shake_left = shake_time
	_shake_step()


func _on_settings_changed() -> void:
	if not _settings.shake:
		_shake_left = 0.0
		_shake_step()


func _shake_step() -> void:
	if _shake_left <= 0.0:
		_camera.offset = Vector2.ZERO
		return
	_camera.offset = Vector2(_rng.randi_range(-shake_strength, shake_strength), _rng.randi_range(-shake_strength, shake_strength))


func _side_x(on_screen: bool) -> float:
	var width: float = get_viewport_rect().size.x
	return width - _side.size.x if on_screen else width


func _show_panel(panel: Control) -> void:
	_side.show()
	_map.visible = panel == _map
	_shop.visible = panel == _shop
	_select.visible = panel == _select
	panel.call(&"focus")


func _pan(to_side: bool) -> void:
	_side.show()
	_tween = create_tween().set_parallel().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tween.tween_property(_camera, ^"position:x", pan_distance if to_side else 0.0, pan_time)
	_tween.tween_property(_side, ^"position:x", _side_x(to_side), pan_time)
	await _tween.finished
	_side.visible = to_side


func _panning() -> bool:
	return _tween != null and _tween.is_running()


func _on_play() -> void:
	if _panning():
		return
	_table.start_round()
	await _pan(false)
	_table.launch_enabled = true


func _on_round_ended(won: bool) -> void:
	_table.launch_enabled = false
	_banner.text = "STAGE CLEARED" if won else "GAME OVER"
	_banner.show()
	_banner_tween = Spring.pop(_banner, _banner_tween, Vector2.ONE * banner_scale, Vector2.ONE, banner_pop_time).set_ignore_time_scale()
	await get_tree().create_timer(banner_time, false).timeout
	_banner.hide()
	if not won:
		_end.show_game_over(_run.stage)
	elif _run.stage == _run.goals.size():
		_end.show_win()
	else:
		_open_shop()


func _open_shop() -> void:
	_shop.restock()
	_show_panel(_shop)
	_pan(true)


func _on_next() -> void:
	if _panning():
		return
	_run.stage += 1
	_show_panel(_map)


func _on_endless() -> void:
	_end.hide()
	_open_shop()


func _on_retry() -> void:
	if _fade.busy:
		return
	_run.new_run()
	_fade.change_scene(scene_file_path)
