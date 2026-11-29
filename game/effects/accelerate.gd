class_name Accelerate
extends Action


func apply(ball: Ball, element: CollisionShape2D, _run: RunScript) -> void:
	var normal: Vector2 = (ball.global_position - element.global_position).normalized()
	ball.linear_velocity = normal * ball.linear_velocity.length() * ball._velocity_factor
	ball._velocity_factor = maxf(0.5, ball._velocity_factor - ball._decrement_on_bounce)


func popup(_ball: Ball) -> String:
	return "SPEED"
