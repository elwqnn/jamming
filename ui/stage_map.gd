extends Control

const RunScript := preload("res://game/run.gd")

signal play_pressed

@export_color_no_alpha var current_color: Color
@export_color_no_alpha var cleared_color: Color

@onready var _run: RunScript = get_node(^"/root/Run")
@onready var _rows: GridContainer = $Box/Rows
@onready var _endless: Label = $Box/Endless
@onready var _play: Button = $Box/Play


func _ready() -> void:
	_play.pressed.connect(play_pressed.emit)
	for i: int in _run.goals.size():
		_rows.add_child(Label.new())
	_run.changed.connect(_show)
	_show()


func focus() -> void:
	_play.grab_focus()


func _show() -> void:
	for i: int in _run.goals.size():
		_mark(_rows.get_child(i) as Label, "%d %d" % [i + 1, _run.goals[i]], i + 1)
	if _run.stage > _run.goals.size():
		_mark(_endless, "STAGE %d %d" % [_run.stage, _run.goal_of(_run.stage)], _run.stage)
	else:
		_mark(_endless, "ENDLESS", _run.goals.size() + 1)


func _mark(label: Label, text: String, stage: int) -> void:
	label.text = ("> " if stage == _run.stage else "") + text
	if stage < _run.stage:
		label.add_theme_color_override(&"font_color", cleared_color)
	elif stage == _run.stage:
		label.add_theme_color_override(&"font_color", current_color)
	else:
		label.remove_theme_color_override(&"font_color")
