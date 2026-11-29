class_name AddChips
extends BumperAction

@export var amount: int = 10


func apply(ball: Ball, _element: CollisionShape2D, _run: RunScript) -> void:
	ball.chips += amount
	ball.play_scoring(&"scoring_chips")


func describe() -> String:
	return "%+d %s" % [amount, TooltipScript.CHIPS]
