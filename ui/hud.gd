extends Control

const RunScript := preload("res://game/run.gd")
const TooltipScript := preload("res://ui/tooltip.gd")

@export var ball: Ball

var _shown_pile: Array[BallType] = []

@onready var _run: RunScript = get_node(^"/root/Run")
@onready var _tooltip: TooltipScript = get_node(^"/root/Tooltip")
@onready var _stage: Label = $Left/Stage
@onready var _goal: Label = $Left/Goal
@onready var _score: Label = $Left/Score/Value
@onready var _chips: RichTextLabel = $Left/Chips
@onready var _launches: Label = $Launches/Value
@onready var _money: Label = $Money/Value
@onready var _deck: Label = $Right/Deck
@onready var _icons: HFlowContainer = $Right/Icons


func _ready() -> void:
	ball.counters_changed.connect(_show_ball)
	_run.changed.connect(_show_run)
	_show_ball()
	_show_run()
	_tooltip.attach(_chips, func() -> String:
		return "%s earned by the ball.\n%s multiplies %s when the ball ends.\nScore = %s x %s when the ball ends." % [TooltipScript.CHIPS, TooltipScript.MULT, TooltipScript.CHIPS, TooltipScript.CHIPS, TooltipScript.MULT]
	)
	_tooltip.attach(_score.get_parent(), func() -> String:
		return "Total score of this round."
	)
	_tooltip.attach(_money.get_parent(), func() -> String:
		return "%s earned in the run." % TooltipScript.MONEY
	)


func _show_ball() -> void:
	_chips.text = "+ [color=#%s]%d[/color] * [color=#%s]%.2f[/color]" % [TooltipScript.CHIPS_HEX, ball.chips, TooltipScript.MULT_HEX, ball.mult]


func _show_run() -> void:
	_stage.text = "STAGE %d" % _run.stage
	_goal.text = str(_run.goal_of(_run.stage))
	_score.text = str(_run.score)
	_launches.text = str(_run.launches_left)
	_money.text = str(_run.money)
	_deck.text = str(_run.draw_pile.size())
	if _shown_pile == _run.draw_pile:
		return
	_shown_pile = _run.draw_pile.duplicate()
	while _icons.get_child_count() > _run.draw_pile.size():
		_icons.get_child(-1).free()
	while _icons.get_child_count() < _run.draw_pile.size():
		var rect := TextureRect.new()
		rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_icons.add_child(rect)
	for i: int in _run.draw_pile.size():
		var texture: Texture2D = _run.draw_pile[i].texture
		var icon := AtlasTexture.new()
		icon.atlas = texture
		icon.region = Rect2(0.0, 0.0, texture.get_height(), texture.get_height())
		(_icons.get_child(i) as TextureRect).texture = icon
