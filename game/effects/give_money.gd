class_name GiveMoney
extends BumperAction

@export var amount: int = 0


func apply(_ball: Ball, run: RunScript) -> void:
	run.money += amount
