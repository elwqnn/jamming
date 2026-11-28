class_name GiveMoney
extends BumperAction

@export var amount: int = 0


func apply(ball: Ball, run: RunScript) -> void:
	run.money += amount
	ball.play_scoring(&"scoring_money")
