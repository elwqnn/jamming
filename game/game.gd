extends Node2D

const RunScript := preload("res://game/run.gd")
const TableScript := preload("res://game/table.gd")
const StageMapScript := preload("res://ui/stage_map.gd")
const ShopScript := preload("res://ui/shop.gd")
const EndScreenScript := preload("res://ui/end_screen.gd")
const FadeScript := preload("res://ui/fade.gd")
const MENU: String = "res://ui/menu.tscn"

@export var pan_time: float = 0.5
@export var pan_distance: float = 150.0
@export var banner_time: float = 1.5

var _tween: Tween

@onready var _run: RunScript = get_node(^"/root/Run")
@onready var _fade: FadeScript = get_node(^"/root/Fade")
@onready var _table: TableScript = $Table
@onready var _camera: Camera2D = $Camera2D
@onready var _side: Control = $UI/Side
@onready var _map: StageMapScript = $UI/Side/StageMap
@onready var _shop: ShopScript = $UI/Side/Shop
@onready var _banner: Label = $UI/Banner
@onready var _end: EndScreenScript = $UI/EndScreen


func _ready() -> void:
	_table.launch_enabled = false
	_table.round_ended.connect(_on_round_ended)
	_map.play_pressed.connect(_on_play)
	_shop.next_pressed.connect(_on_next)
	_end.retry_pressed.connect(_on_retry)
	_end.menu_pressed.connect(_fade.change_scene.bind(MENU))
	_end.endless_pressed.connect(_on_endless)
	_camera.position.x = pan_distance
	_side.position.x = _side_x(true)
	_show_panel(_map)


func _side_x(on_screen: bool) -> float:
	var width: float = get_viewport_rect().size.x
	return width - _side.size.x if on_screen else width


func _show_panel(panel: Control) -> void:
	_side.show()
	_map.visible = panel == _map
	_shop.visible = panel == _shop
	panel.call(&"focus")


func _pan(to_side: bool) -> void:
	_side.show()
	_tween = create_tween().set_parallel()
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
	await get_tree().create_timer(banner_time, false).timeout
	_banner.hide()
	if not won:
		_end.show_game_over(_run.stage)
	elif _run.stage == _run.goals.size():
		_end.show_win()
	else:
		_open_shop()


func _open_shop() -> void:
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
