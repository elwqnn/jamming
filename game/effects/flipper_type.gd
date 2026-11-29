class_name FlipperType
extends Resource

@export var title: String
@export var texture: Texture2D
@export_range(0.0, 1.0, 0.0001) var chance: float = 0.0
@export var actions: Array[Action] = []


func describe() -> String:
	var text: String = Action.describe_all(actions)

	if text.is_empty() or chance <= 0.0:
		return "No effect"

	return "%s%% per shot: %s" % [String.num(chance * 100.0, 2).trim_suffix(".0"), text]
