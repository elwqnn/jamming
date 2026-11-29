class_name First
extends Action

var count: int = 0

func apply(_ball: Ball, _element: CollisionShape2D, _run: RunScript) -> void:
	pass


func describe() -> String:
	return "only if first bumper hit this launch"


func can_double() -> bool:
	return false
