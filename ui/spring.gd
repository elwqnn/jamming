class_name Spring
extends RefCounted


static func pop(node: CanvasItem, old: Tween, from: Vector2, to: Vector2, time: float) -> Tween:
	if old:
		old.kill()
	node.set(&"scale", from)
	var tween: Tween = node.create_tween()
	tween.tween_property(node, ^"scale", to, time).from(from).set_trans(Tween.TRANS_SPRING).set_ease(Tween.EASE_OUT)
	return tween
