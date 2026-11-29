extends Control

const RunScript := preload("res://game/run.gd")
const TooltipScript := preload("res://ui/tooltip.gd")

@export var ball: Ball
@export var pop_scale: float = 1.15
@export_range(0.0, 1.0, 0.01, "suffix:s") var pop_time: float = 0.3
@export_range(0.0, 2.0, 0.01, "suffix:s") var count_time: float = 0.4
@export_range(0.0, 1.0, 0.01, "suffix:s") var slide_time: float = 0.2
@export var slots: int = 4
@export var slot_step: float = 14.0
@export var slot_origin: Vector2 = Vector2(2.0, 2.0)

var _shown_pile: Array[BallType] = []
var _pops: Dictionary[Control, Tween] = {}
var _score_shown: int = 0
var _score_to: int = 0
var _count: Tween
var _pile_queued: bool = false
var _tray_pile: Array[BallType] = []
var _tray_pile_size: int = 0
var _tray_shown: Array[BallType] = []
var _slide: Tween

@onready var _run: RunScript = get_node(^"/root/Run")
@onready var _tooltip: TooltipScript = get_node(^"/root/Tooltip")
@onready var _stage: Label = $Left/Stage
@onready var _goal: Label = $Left/Goal
@onready var _score: Label = $Left/Score/Value
@onready var _chips: RichTextLabel = $Left/Chips
@onready var _money: Label = $Money/Value
@onready var _deck: Label = $Right/Deck
@onready var _icons: HFlowContainer = $Right/Icons
@onready var _tray: TextureRect = $Next/Tray


func _ready() -> void:
	ball.counters_changed.connect(_show_ball)
	_run.changed.connect(_show_run)
	for label: Control in [_stage, _goal, _score, _chips, _money, _deck]:
		label.pivot_offset_ratio = Vector2(0.0, 0.5)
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
	_set_label(_money, str(_run.money))
	if not _pile_queued:
		_pile_queued = true
		_show_pile.call_deferred()


func _show_pile() -> void:
	_pile_queued = false
	var pile: Array[BallType] = _run.draw_pile
	var split: int = clampi(_run.launches_left, 0, pile.size())
	var drawn: bool = is_same(pile, _tray_pile) and pile.size() == _tray_pile_size - 1
	_tray_pile = pile
	_tray_pile_size = pile.size()
	_show_tray(pile.slice(0, mini(split, slots)), drawn)
	var deck: Array[BallType] = pile.slice(split)
	_set_label(_deck, str(deck.size()))
	if _shown_pile == deck:
		return
	_shown_pile = deck
	_fill(_icons, deck)


func _show_tray(types: Array[BallType], drawn: bool) -> void:
	if not drawn and types == _tray_shown:
		return
	_tray_shown = types
	if _slide:
		_slide.kill()
		_slide = null
	_fill(_tray, types)
	var slide: bool = drawn and slide_time > 0.0 and not types.is_empty()
	for i: int in types.size():
		(_tray.get_child(i) as Control).position = _slot(i + 1 if slide else i)
	if not slide:
		return
	_slide = create_tween().set_parallel()
	for i: int in types.size():
		_slide.tween_property(_tray.get_child(i), ^"position", _slot(i), slide_time)


func _slot(i: int) -> Vector2:
	return slot_origin + Vector2(0.0, slot_step * i)


func _fill(box: Control, types: Array[BallType]) -> void:
	while box.get_child_count() > types.size():
		box.get_child(-1).free()
	while box.get_child_count() < types.size():
		var rect := TextureRect.new()
		rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_child(rect)
	for i: int in types.size():
		var texture: Texture2D = types[i].texture
		var icon := AtlasTexture.new()
		icon.atlas = texture
		icon.region = Rect2(0.0, 0.0, texture.get_height(), texture.get_height())
		(box.get_child(i) as TextureRect).texture = icon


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
