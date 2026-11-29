class_name GiveMoney
extends BumperAction

@export var amount: int = 5


func apply(ball: Ball, _element: CollisionShape2D, run: RunScript) -> void:
	run.money += amount
	ball.play_scoring(&"scoring_money")


func describe() -> String:
	return "%+d %s" % [amount, TooltipScript.MONEY]
