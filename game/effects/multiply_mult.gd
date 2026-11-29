class_name MultiplyMult
extends Action

const COLOR := Color("#ff306c")

@export var factor: float = 1.2


func apply(ball: Ball, _element: CollisionShape2D, _run: RunScript) -> void:
	ball.mult *= factor
	ball.play_scoring(&"scoring_mult")


func describe() -> String:
	return "%s x%s" % [TooltipScript.MULT, String.num(factor, 2)]


func popup(_ball: Ball) -> String:
	return "X%s" % String.num(factor, 2)


func popup_color() -> Color:
	return COLOR
