extends Control

const RunScript := preload("res://game/run.gd")
const TooltipScript := preload("res://ui/tooltip.gd")

@export var ball: Ball
@export var pop_scale: float = 1.15
@export_range(0.0, 1.0, 0.01, "suffix:s") var pop_time: float = 0.3
@export_range(0.0, 2.0, 0.01, "suffix:s") var count_time: float = 0.4

var _shown_pile: Array[BallType] = []
var _pops: Dictionary[Control, Tween] = {}
var _score_shown: int = 0
var _score_to: int = 0
var _count: Tween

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
	for label: Control in [_stage, _goal, _score, _chips, _money, _deck]:
		label.pivot_offset_ratio = Vector2(0.0, 0.5)
	_launches.pivot_offset_ratio = Vector2(1.0, 0.5)
	_score_to = _run.score
	_set_score(_score_to)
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
	_set_label(_chips, "+ [color=#%s]%d[/color] * [color=#%s]%.2f[/color]" % [TooltipScript.CHIPS_HEX, ball.chips, TooltipScript.MULT_HEX, ball.mult])


func _show_run() -> void:
	_set_label(_stage, "STAGE %d" % _run.stage)
	_set_label(_goal, str(_run.goal_of(_run.stage)))
	_show_score()
	_set_label(_launches, str(_run.launches_left))
	_set_label(_money, str(_run.money))
	_set_label(_deck, str(_run.draw_pile.size()))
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


func _set_label(label: Control, text: String) -> void:
	var old: String = label.get(&"text")
	if old == text:
		return
	label.set(&"text", text)
	if not old.is_empty():
		_pop(label)


func _pop(label: Control) -> void:
	_pops[label] = Spring.pop(label, _pops.get(label), Vector2.ONE * pop_scale, Vector2.ONE, pop_time)


func _show_score() -> void:
	if _run.score == _score_to:
		return
	_score_to = _run.score
	if _count:
		_count.kill()
	if _score_to <= _score_shown or count_time <= 0.0:
		_set_score(_score_to)
		_pop(_score)
		return
	_count = create_tween()
	_count.tween_method(_set_score, float(_score_shown), float(_score_to), count_time)
	_count.tween_callback(_pop.bind(_score))


func _set_score(value: float) -> void:
	_score_shown = roundi(value)
	_score.text = str(_score_shown)
