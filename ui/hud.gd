extends VBoxContainer

const RunScript := preload("res://game/run.gd")
const TooltipScript := preload("res://ui/tooltip.gd")

@export var ball: Ball

@onready var _run: RunScript = get_node(^"/root/Run")
@onready var _tooltip: TooltipScript = get_node(^"/root/Tooltip")
@onready var _chips: Label = $Chips
@onready var _mult: Label = $Mult
@onready var _score: Label = $Score
@onready var _money: Label = $Money


func _ready() -> void:
	ball.counters_changed.connect(_show_ball)
	_run.changed.connect(_show_run)
	_show_ball()
	_show_run()
	_tooltip.attach(_chips, func() -> String:
		return "%s earned by the ball.\nScore = %s x %s when the ball ends." % [TooltipScript.CHIPS, TooltipScript.CHIPS, TooltipScript.MULT]
	)
	_tooltip.attach(_mult, func() -> String:
		return "Multiplies %s when the ball ends." % TooltipScript.CHIPS
	)
	_tooltip.attach(_score, func() -> String:
		return "Total score of the run."
	)
	_tooltip.attach(_money, func() -> String:
		return "%s earned in the run." % TooltipScript.MONEY
	)


func _show_ball() -> void:
	_chips.text = "CHIPS\n%d" % ball.chips
	_mult.text = "MULT\nX%.2f" % ball.mult


func _show_run() -> void:
	_score.text = "SCORE\n%d" % _run.score
	_money.text = "MONEY\n%d" % _run.money
