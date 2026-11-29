extends Node

signal changed

const STANDARD := preload("res://assets/balls/standard.tres")
const GOLD := preload("res://assets/balls/gold.tres")
const BASKETBALL := preload("res://assets/balls/basketball.tres")

var score: int = 0:
	set(value):
		score = value
		changed.emit()

var money: int = 0:
	set(value):
		money = value
		changed.emit()

var deck: Array[BallType] = [STANDARD, STANDARD, GOLD, BASKETBALL]

func add_ball(type: BallType) -> void:
	deck.append(type)
	changed.emit()


func remove_ball(index: int) -> void:
	deck.remove_at(index)
	changed.emit()
