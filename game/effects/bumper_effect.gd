class_name BumperEffect
extends Resource

@export var actions: Array[BumperAction] = []
@export var once_per_ball: bool = false
@export var on_color_switch: bool = false


func describe() -> String:
	var text: String = BumperAction.describe_all(actions)

	if text.is_empty():
		return ""

	if once_per_ball:
		text += " (once per ball)"

	if on_color_switch:
		text += " (on color switch)"

	return text
