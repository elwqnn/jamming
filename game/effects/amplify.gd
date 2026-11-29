class_name Amplify
extends Action

const COLOR := Color("#f018f0")


func apply(ball: Ball, _element: CollisionShape2D, _run: RunScript) -> void:
	ball.amplified = true


func describe() -> String:
	return "next effect x2"


func popup(_ball: Ball) -> String:
	return "X2 NEXT"


func popup_color() -> Color:
	return COLOR


func can_double() -> bool:
	return false
