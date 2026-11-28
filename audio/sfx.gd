extends Node


func play(id: StringName, pitch: float = 1.0) -> void:
	var player := get_node_or_null(NodePath(id)) as AudioStreamPlayer
	if not player:
		push_error("Sfx: unknown sound id '%s'" % id)
		return
	player.pitch_scale = pitch
	player.play()
