extends VBoxContainer

const RunScript := preload("res://game/run.gd")

@export var ball: Ball

@onready var _run: RunScript = get_node(^"/root/Run")
@onready var _chips: Label = $Chips
@onready var _mult: Label = $Mult
@onready var _score: Label = $Score
@onready var _money: Label = $Money


func _ready() -> void:
	ball.counters_changed.connect(_show_ball)
	_run.changed.connect(_show_run)
	_show_ball()
	_show_run()


func _show_ball() -> void:
	_chips.text = "CHIPS\n%d" % ball.chips
	_mult.text = "MULT\nX%.2f" % ball.mult


func _show_run() -> void:
	_score.text = "SCORE\n%d" % _run.score
	_money.text = "MONEY\n%d" % _run.money
