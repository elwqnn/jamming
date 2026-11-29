class_name GiveFruit
extends Action

const COLOR := Color("#48ff00")

@export var fruits: Array[StringName] = [&"cherry", &"lemon"]
@export var max_fruits: int = 3


func apply(_ball: Ball, _element: CollisionShape2D, run: RunScript) -> void:
	if run.fruits.size() < max_fruits:
		run.fruits.append(fruits.pick_random())


func describe() -> String:
	return "+1 fruit (max %d)" % max_fruits


func popup(ball: Ball) -> String:
	var run: RunScript = ball.get_node(^"/root/Run")

	return "+FRUIT" if run.fruits.size() < max_fruits else ""


func popup_color() -> Color:
	return COLOR
