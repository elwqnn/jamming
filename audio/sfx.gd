extends Node

var _plays: int = 0


func _ready() -> void:
	for child: Node in get_children():
		var copies: Array[Node] = []
		for i: int in int(child.get_meta(&"voices", 1)) - 1:
			copies.append(child.duplicate())
		for copy: Node in copies:
			child.add_child(copy)


func play(id: StringName, pitch: float = 1.0) -> void:
	var player := get_node_or_null(NodePath(id)) as AudioStreamPlayer
	if not player:
		push_error("Sfx: unknown sound id '%s'" % id)
		return
	var voice: AudioStreamPlayer = player
	for child: Node in player.get_children():
		var candidate := child as AudioStreamPlayer
		if voice.playing and (not candidate.playing or _start_of(candidate) < _start_of(voice)):
			voice = candidate
	_plays += 1
	voice.set_meta(&"start", _plays)
	voice.pitch_scale = pitch
	voice.play()


func _start_of(voice: AudioStreamPlayer) -> int:
	return int(voice.get_meta(&"start", 0))
