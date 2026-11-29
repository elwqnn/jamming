class_name PowerUp
extends Resource

const RunScript := preload("res://game/run.gd")

@export var display_name: String = ""
@export_multiline var description: String = ""
@export var price: int = 5
@export var icon: Texture2D


func can_apply(run: RunScript, index: int) -> bool:
	return index >= 0 and index < run.deck.size()


func apply(run: RunScript, index: int) -> bool:
	if not can_apply(run, index):
		return false
	_execute(run, index)
	return true


func _execute(_run: RunScript, _index: int) -> void:
	pass
