class_name Action
extends Resource

const RunScript := preload("res://game/run.gd")
const TooltipScript := preload("res://ui/tooltip.gd")


static func describe_all(actions: Array[Action]) -> String:
	var parts: PackedStringArray = []

	for action: Action in actions:
		if not action:
			continue

		var text: String = action.describe()

		if not text.is_empty():
			parts.append(text)

	return ", ".join(parts)


static func apply_all(actions: Array[Action], ball: Ball, element: CollisionShape2D, run: RunScript) -> Array[Array]:
	var texts: Array[Array] = []
	var twice: bool = ball.amplified and actions.any(func(action: Action) -> bool: return action and action.can_double())

	if twice:
		ball.amplified = false

	for action: Action in actions:
		if not action:
			continue

		for i: int in (2 if twice and action.can_double() else 1):
			var text: String = action.popup(ball)

			action.apply(ball, element, run)
			if not text.is_empty():
				texts.append([text, action.popup_color()])

	return texts


func apply(_ball: Ball, _element: CollisionShape2D, _run: RunScript) -> void:
	pass


func describe() -> String:
	return ""


func popup(_ball: Ball) -> String:
	return ""


func popup_color() -> Color:
	return Ball.NEUTRAL_COLOR


func can_double() -> bool:
	return true
