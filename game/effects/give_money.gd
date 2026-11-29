class_name GiveMoney
extends Action

const COLOR := Color("#ffe74c")

@export var amount: int = 5


func apply(ball: Ball, _element: CollisionShape2D, run: RunScript) -> void:
	run.money += amount
	ball.play_scoring(&"scoring_money")


func describe() -> String:
	return "%+d %s" % [amount, TooltipScript.MONEY]


func popup(_ball: Ball) -> String:
	return "%s$%d" % ["-" if amount < 0 else "+", absi(amount)]


func popup_color() -> Color:
	return COLOR
