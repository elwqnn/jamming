extends Control

const RunScript := preload("res://game/run.gd")
const TooltipScript := preload("res://ui/tooltip.gd")

@export var ball: Ball
@export var pop_scale: float = 1.15
@export_range(0.0, 1.0, 0.01, "suffix:s") var pop_time: float = 0.3
@export_range(0.0, 2.0, 0.01, "suffix:s") var count_time: float = 0.4

var _shown_pile: Array[BallType] = []
var _pops: Dictionary[Label, Tween] = {}
var _score_shown: int = 0
var _score_to: int = 0
var _count: Tween

@onready var _run: RunScript = get_node(^"/root/Run")
@onready var _tooltip: TooltipScript = get_node(^"/root/Tooltip")
@onready var _stage: Label = $Left/Stage
@onready var _score: Label = $Left/Score
@onready var _chips: Label = $Left/Chips
@onready var _launches: Label = $Left/Launches
@onready var _money: Label = $Left/Money
@onready var _deck: Label = $Right/Deck
@onready var _icons: HFlowContainer = $Right/Icons


func _ready() -> void:
	ball.counters_changed.connect(_show_ball)
	_run.changed.connect(_show_run)
	for label: Label in [_stage, _score, _chips, _launches, _money, _deck]:
		label.pivot_offset_ratio = Vector2(0.0, 0.5)
	_score_to = _run.score
	_set_score(_score_to)
	_show_ball()
	_show_run()
	_tooltip.attach(_chips, func() -> String:
		return "%s earned by the ball.\n%s multiplies %s when the ball ends.\nScore = %s x %s when the ball ends." % [TooltipScript.CHIPS, TooltipScript.MULT, TooltipScript.CHIPS, TooltipScript.CHIPS, TooltipScript.MULT]
	)
	_tooltip.attach(_score, func() -> String:
		return "Total score of this round."
	)
	_tooltip.attach(_money, func() -> String:
		return "%s earned in the run." % TooltipScript.MONEY
	)


func _show_ball() -> void:
	_set_label(_chips, "CHIPS X MULT\n%d X %.2f" % [ball.chips, ball.mult])


func _show_run() -> void:
	_set_label(_stage, "STAGE %d\nGOAL %d" % [_run.stage, _run.goal_of(_run.stage)])
	_show_score()
	_set_label(_launches, "LAUNCHES\n%d" % _run.launches_left)
	_set_label(_money, "MONEY\n%d" % _run.money)
	_set_label(_deck, "DECK\n%d" % _run.draw_pile.size())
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


func _set_label(label: Label, text: String) -> void:
	if label.text == text:
		return
	var popping: bool = not label.text.is_empty()
	label.text = text
	if popping:
		_pop(label)


func _pop(label: Label) -> void:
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
	_score.text = "SCORE\n%d" % _score_shown
