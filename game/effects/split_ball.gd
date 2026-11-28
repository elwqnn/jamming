class_name SplitBall
extends BumperAction


func apply(ball: Ball, _element: CollisionShape2D, _run: RunScript) -> void:
	ball.split()
