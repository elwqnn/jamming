class_name Accelerate
extends Action

@export var factor: float = 1.5


func apply(ball: Ball, _run: RunScript) -> void:
	ball.linear_velocity *= factor
