extends Node

signal changed

@export var starting_deck: Array[BallType] = []
@export var starting_flippers: FlipperType
@export var launches_per_round: int = 4
@export var goals: Array[int] = []
@export var endless_factor: float = 1.5

var stage: int = 1:
	set(value):
		stage = value
		changed.emit()

var score: int = 0:
	set(value):
		score = value
		changed.emit()

var money: int = 0:
	set(value):
		money = value
		changed.emit()

var launches_left: int = 0:
	set(value):
		launches_left = value
		changed.emit()

var flippers: FlipperType:
	set(value):
		flippers = value
		changed.emit()

var deck: Array[BallType] = []
var draw_pile: Array[BallType] = []
var fruits: Array[StringName] = []


func _ready() -> void:
	new_run()


func new_run() -> void:
	stage = 1
	money = 0
	deck = starting_deck.duplicate()
	flippers = starting_flippers
	fruits.clear()
	start_round()


func start_round() -> void:
	score = 0
	draw_pile = deck.duplicate()
	draw_pile.shuffle()
	launches_left = launches_per_round


func draw() -> BallType:
	var type: BallType = draw_pile.pop_front()
	changed.emit()
	return type


func goal_of(n: int) -> int:
	if n <= goals.size():
		return goals[n - 1]
	var goal: int = goals.back()
	for i: int in n - goals.size():
		goal = roundi(goal * endless_factor)
	return goal
