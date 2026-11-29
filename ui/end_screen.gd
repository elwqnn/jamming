extends Control

signal retry_pressed
signal endless_pressed
signal menu_pressed

@export var pop_scale: float = 0.8
@export_range(0.0, 1.0, 0.01, "suffix:s") var pop_time: float = 0.3

var _pop: Tween

@onready var _box: Control = $Box
@onready var _title: Label = $Box/Title
@onready var _stage: Label = $Box/Stage
@onready var _retry: Button = $Box/Retry
@onready var _endless: Button = $Box/Endless
@onready var _menu: Button = $Box/Menu


func _ready() -> void:
	_retry.pressed.connect(retry_pressed.emit)
	_endless.pressed.connect(endless_pressed.emit)
	_menu.pressed.connect(menu_pressed.emit)


func show_game_over(stage: int) -> void:
	_title.text = "GAME OVER"
	_stage.text = "STAGE %d" % stage
	_open(false)


func show_win() -> void:
	_title.text = "YOU WIN"
	_open(true)


func _open(won: bool) -> void:
	_stage.visible = not won
	_retry.visible = not won
	_endless.visible = won
	show()
	_pop = Spring.pop(_box, _pop, Vector2.ONE * pop_scale, Vector2.ONE, pop_time).set_ignore_time_scale()
	(_endless if won else _retry).grab_focus()
