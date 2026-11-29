class_name SplitBall
extends Action


func apply(ball: Ball, _element: CollisionShape2D, _run: RunScript) -> void:
	ball.split()


func describe() -> String:
	return "splits the ball"


func popup(ball: Ball) -> String:
	return "SPLIT" if ball.can_split() else ""
