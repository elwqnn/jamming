extends Control

const RunScript := preload("res://game/run.gd")

const CHERRY_COST: int = 10
const LEMON_COST: int = 8

signal next_pressed

@onready var _run: RunScript = get_node(^"/root/Run")
@onready var _money: Label = $Box/Money
@onready var _ball_select: OptionButton = $Box/BallSelect
@onready var _cherry_button: Button = $Box/Upgrades/Cherry
@onready var _lemon_button: Button = $Box/Upgrades/Lemon
@onready var _next: Button = $Box/Next

var _selected_ball: int = -1
var _ball_numbers: Dictionary[int, int] = {}
var _next_ball_number: int = 1


func _ready() -> void:
	_next.pressed.connect(next_pressed.emit)
	_cherry_button.pressed.connect(_purchase_cherry)
	_lemon_button.pressed.connect(_purchase_lemon)
	_ball_select.item_selected.connect(_on_ball_selected)
	_run.changed.connect(_show)
	_show()


func focus() -> void:
	_next.grab_focus()


func _show() -> void:
	_money.text = "MONEY %d $" % _run.money
	_refresh_balls()
	_cherry_button.disabled = _run.money < CHERRY_COST or _run.deck.is_empty()
	_lemon_button.disabled = _run.money < LEMON_COST or _run.deck.size() <= 1


func _refresh_balls() -> void:
	if _ball_select.item_count != _run.deck.size():
		_ball_select.clear()
		for i: int in _run.deck.size():
			_ball_select.add_item("")
		if not _run.deck.is_empty():
			_selected_ball = clampi(_selected_ball, 0, _run.deck.size() - 1)
			_ball_select.select(_selected_ball)
		else:
			_selected_ball = -1

	for i: int in _run.deck.size():
		var ball_type: BallType = _run.deck[i]
		var instance_id: int = ball_type.get_instance_id()
		if not _ball_numbers.has(instance_id):
			_ball_numbers[instance_id] = _next_ball_number
			_next_ball_number += 1
		_ball_select.set_item_metadata(i, instance_id)
		_ball_select.set_item_text(i, "#%02d  %s  (%d shots)" % [_ball_numbers[instance_id], ball_type.title, ball_type.max_shots])


func _on_ball_selected(index: int) -> void:
	_selected_ball = index


func _purchase_cherry() -> void:
	var index: int = _selected_deck_index()
	if _run.money < CHERRY_COST or index < 0 or index >= _run.deck.size():
		return

	var copy: BallType = _run.deck[index].duplicate(true) as BallType
	_run.deck.insert(index + 1, copy)
	_run.money -= CHERRY_COST


func _purchase_lemon() -> void:
	var index: int = _selected_deck_index()
	if _run.money < LEMON_COST or _run.deck.size() <= 1 or index < 0 or index >= _run.deck.size():
		return

	_run.deck.remove_at(index)
	_run.money -= LEMON_COST


func _selected_deck_index() -> int:
	if _selected_ball < 0 or _selected_ball >= _ball_select.item_count:
		return -1

	var selected_id: Variant = _ball_select.get_item_metadata(_selected_ball)
	if not selected_id is int:
		return -1
	var selected_instance_id: int = int(selected_id)
	for i: int in _run.deck.size():
		if _run.deck[i].get_instance_id() == selected_instance_id:
			return i
	return -1
