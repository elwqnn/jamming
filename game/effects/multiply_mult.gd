class_name MultiplyMult
extends BumperAction

@export var factor: float = 1.2


func apply(ball: Ball, _element: CollisionShape2D, _run: RunScript) -> void:
	ball.mult *= factor
	ball.play_scoring(&"scoring_mult")
