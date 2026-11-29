extends CanvasLayer

@export var fade_time: float = 0.3

var busy: bool = false

@onready var _rect: ColorRect = $Rect


func change_scene(path: String) -> void:
	if busy:
		return
	busy = true
	await _fade_to(1.0)
	if get_tree().change_scene_to_file(path) == OK:
		get_tree().paused = false
		await get_tree().scene_changed
	await _fade_to(0.0)
	busy = false


func _input(_event: InputEvent) -> void:
	if busy:
		get_viewport().set_input_as_handled()


func _fade_to(alpha: float) -> void:
	await create_tween().set_ignore_time_scale().tween_property(_rect, ^"color:a", alpha, fade_time).finished
