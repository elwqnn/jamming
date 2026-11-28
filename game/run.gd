extends Node

signal changed

var score: int = 0:
	set(value):
		score = value
		changed.emit()

var money: int = 0:
	set(value):
		money = value
		changed.emit()
