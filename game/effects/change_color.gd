class_name ChangeColor
extends BumperAction


func apply(_ball: Ball, run: RunScript) -> void:
	var color: Ball.State = _ball.state
	match color:
		Ball.State.BLUE:
			_ball.state = Ball.State.RED
		Ball.State.RED:
			_ball.state = Ball.State.BLUE
		
	
