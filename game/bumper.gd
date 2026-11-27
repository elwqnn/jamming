class_name Bumper
extends StaticBody2D

signal hit(ball: Ball)

@export var kick_speed: float = 250.0


func on_ball_contact(ball: Ball) -> void:
	var normal: Vector2 = (ball.global_position - global_position).normalized()
	ball.linear_velocity = normal * maxf(kick_speed, ball.linear_velocity.length())
	hit.emit(ball)
