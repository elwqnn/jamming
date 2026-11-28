extends Node

const SOUNDS: Dictionary[StringName, Array] = {
	&"bumper": [preload("res://assets/sounds/bumper_high.wav"), preload("res://assets/sounds/bumper_low.wav")],
	&"flipper": [preload("res://assets/sounds/flipper.wav")],
}

@export_range(1, 32) var voices: int = 4
@export var pitch_min: float = 0.95
@export var pitch_max: float = 1.05
@export var volume_db: float = 0.0

var _pools: Dictionary[AudioStream, Array] = {}
var _next: Dictionary[AudioStream, int] = {}


func _ready() -> void:
	for streams: Array in SOUNDS.values():
		for stream: AudioStream in streams:
			if _pools.has(stream):
				continue
			var pool: Array[AudioStreamPlayer] = []
			for i: int in voices:
				var player := AudioStreamPlayer.new()
				player.stream = stream
				player.bus = &"Master"
				add_child(player)
				pool.append(player)
			_pools[stream] = pool
			_next[stream] = 0


func play(id: StringName) -> void:
	if not SOUNDS.has(id):
		push_error("Sfx: unknown sound id '%s'" % id)
		return
	var pitch: float = randf_range(pitch_min, pitch_max)
	for stream: AudioStream in SOUNDS[id]:
		var pool: Array = _pools[stream]
		var index: int = _next[stream]
		_next[stream] = (index + 1) % pool.size()
		var player: AudioStreamPlayer = pool[index]
		player.pitch_scale = pitch
		player.volume_db = volume_db
		player.play()
