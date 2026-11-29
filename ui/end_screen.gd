extends Control

signal retry_pressed
signal endless_pressed
signal menu_pressed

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
	(_endless if won else _retry).grab_focus()
