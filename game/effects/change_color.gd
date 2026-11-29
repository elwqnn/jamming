class_name ChangeColor
extends BumperAction


func apply(_ball: Ball, _element: CollisionShape2D, _run: RunScript) -> void:
	var color: Ball.State = _ball.state
	match color:
		Ball.State.BLUE:
			_ball.state = Ball.State.RED
		Ball.State.RED:
			_ball.state = Ball.State.BLUE


func describe() -> String:
	var blue: String = TooltipScript.state_name(Ball.State.BLUE)
	var red: String = TooltipScript.state_name(Ball.State.RED)

	return "swaps %s and %s" % [blue, red]
