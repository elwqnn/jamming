class_name BumperAction
extends Resource

const RunScript := preload("res://game/run.gd")
const TooltipScript := preload("res://ui/tooltip.gd")


static func describe_all(actions: Array[BumperAction]) -> String:
	var parts: PackedStringArray = []

	for action: BumperAction in actions:
		if not action:
			continue

		var text: String = action.describe()

		if not text.is_empty():
			parts.append(text)

	return ", ".join(parts)


func apply(_ball: Ball, _element: CollisionShape2D, _run: RunScript) -> void:
	pass


func describe() -> String:
	return ""
