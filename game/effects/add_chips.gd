class_name AddChips
extends BumperAction

@export var amount: int = 0


func apply(ball: Ball, _run: RunScript) -> void:
	ball.chips += amount
	ball.play_scoring(&"scoring_chips")
