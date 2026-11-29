extends Control

const RunScript := preload("res://game/run.gd")

signal next_pressed

@onready var _run: RunScript = get_node(^"/root/Run")
@onready var _money: Label = $Box/Money
@onready var _next: Button = $Box/Next


func _ready() -> void:
	_next.pressed.connect(next_pressed.emit)
	_run.changed.connect(_show)
	_show()


func focus() -> void:
	_next.grab_focus()


func _show() -> void:
	_money.text = "MONEY %d" % _run.money
