class_name MultiplyMult
extends BumperAction

@export var factor: float = 1.0


func apply(ball: Ball, _run: RunScript) -> void:
	ball.mult *= factor
	ball.play_scoring(&"scoring_mult")
