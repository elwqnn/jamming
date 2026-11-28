class_name GiveMoney
extends Action

@export var amount: int = 5


func apply(ball: Ball, run: RunScript) -> void:
	run.money += amount
	ball.play_scoring(&"scoring_money")
