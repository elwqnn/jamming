class_name FloatingText
extends Label

const SCENE: String = "res://game/floating_text.tscn"

@export var rise: float = 12.0
@export_range(0.05, 3.0, 0.05, "suffix:s") var rise_time: float = 0.6
@export var gap: float = 9.0
@export_range(0.01, 1.0, 0.01, "suffix:s") var pop_time: float = 0.15


static func spawn(parent: Node, at: Vector2, texts: Array[Array]) -> void:
	if texts.is_empty():
		return
	var scene := load(SCENE) as PackedScene
	for i: int in texts.size():
		var label := scene.instantiate() as FloatingText
		parent.add_child(label)
		label.pop(texts[i][0], texts[i][1], at, i)


func pop(value: String, color: Color, at: Vector2, index: int) -> void:
	text = value
	add_theme_color_override(&"font_color", color)
	notification(NOTIFICATION_THEME_CHANGED)
	size = get_minimum_size()
	pivot_offset = size / 2.0
	global_position = (at - size / 2.0 - Vector2(0.0, gap * index)).round()
	scale = Vector2.ZERO
	var tween := create_tween().set_parallel()
	tween.tween_property(self, ^"scale", Vector2.ONE, pop_time).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, ^"position:y", position.y - rise, rise_time)
	tween.chain().tween_callback(queue_free)
