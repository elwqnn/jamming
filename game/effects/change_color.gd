class_name ChangeColor
extends Action


func apply(ball: Ball, _run: RunScript) -> void:
	match ball.state:
		Ball.State.BLUE:
			ball.state = Ball.State.RED
		Ball.State.RED:
			ball.state = Ball.State.BLUE
