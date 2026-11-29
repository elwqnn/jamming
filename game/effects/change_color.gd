class_name ChangeColor
extends Action


func apply(ball: Ball, _element: CollisionShape2D, _run: RunScript) -> void:
	match ball.state:
		Ball.State.BLUE:
			ball.state = Ball.State.RED
		Ball.State.RED:
			ball.state = Ball.State.BLUE


func describe() -> String:
	var blue: String = TooltipScript.state_name(Ball.State.BLUE)
	var red: String = TooltipScript.state_name(Ball.State.RED)

	return "swaps %s and %s" % [blue, red]


func popup(_ball: Ball) -> String:
	return "SWAP"


func can_double() -> bool:
	return false
