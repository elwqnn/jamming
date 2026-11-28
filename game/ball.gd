class_name Ball
extends RigidBody2D

const SfxScript := preload("res://audio/sfx.gd")
const SEMITONE: float = pow(2.0, 1.0 / 12.0)

signal broken(at: Vector2, color: Color)
signal counters_changed

enum State { NEUTRAL, BLUE, RED }

@export var type: BallType:
	set(value):
		type = value
		if is_node_ready():
			_sprite.texture = type.texture
@export_color_no_alpha var neutral_shard_color: Color
@export_color_no_alpha var blue_shard_color: Color
@export_color_no_alpha var red_shard_color: Color
@export var chain_timeout: float = 0.5
@export var chain_pitch_max: float = 2.0

var state: State = State.NEUTRAL:
	set(value):
		state = value
		_sprite.frame = value

var shots: int = 0:
	set(value):
		shots = value
		_cracks.frame = _crack_frame_of(value)

var chips: int = 0:
	set(value):
		chips = value
		counters_changed.emit()

var mult: float = 1.0:
	set(value):
		mult = value
		counters_changed.emit()

var max_shots: int:
	get:
		return type.max_shots

var generation: int = 0

var used_once: Dictionary[String, bool] = {}

var _spawn_point: Vector2
var _launch_velocity: Vector2
var _launch_pending: bool = false
var _chain_pitch: float = 1.0
var _last_bumper_hit_ms: int = 0

@onready var _sprite: Sprite2D = $Sprite2D
@onready var _cracks: Sprite2D = $Cracks
@onready var _sfx: SfxScript = get_node(^"/root/Sfx")


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	_sprite.texture = type.texture
	shots = max_shots


func respawn(at: Vector2) -> void:
	_launch_pending = false
	freeze = true
	_spawn_point = at
	global_transform = Transform2D(0.0, at)
	linear_velocity = Vector2.ZERO
	angular_velocity = 0.0
	state = State.NEUTRAL
	shots = max_shots
	generation = 0
	chips = 0
	mult = 1.0
	used_once.clear()
	_reset_chain()


func ball_score() -> int:
	return floori(chips * mult)


func launch(velocity: Vector2) -> void:
	_launch_velocity = velocity
	_launch_pending = true
	freeze = false


func take_shot(color: State) -> void:
	if shots <= 0:
		shatter()
		return
	shots -= 1
	state = color


func shatter() -> void:
	broken.emit(global_position, _shard_color_of(state))


func _physics_process(_delta: float) -> void:
	if freeze:
		return
	for body: Node in get_colliding_bodies():
		if body.has_method(&"on_ball_touching"):
			body.call(&"on_ball_touching", self)
			if freeze:
				return


func _integrate_forces(body_state: PhysicsDirectBodyState2D) -> void:
	if _launch_pending:
		_launch_pending = false
		body_state.transform = Transform2D(0.0, _spawn_point)
		body_state.linear_velocity = _launch_velocity
		body_state.angular_velocity = 0.0


func play_scoring(id: StringName) -> void:
	var now: int = Time.get_ticks_msec()
	if now - _last_bumper_hit_ms > chain_timeout * 1000.0:
		_reset_chain()
	_last_bumper_hit_ms = now
	_sfx.play(id, _chain_pitch)
	_chain_pitch = minf(_chain_pitch * SEMITONE, chain_pitch_max)


func _reset_chain() -> void:
	_chain_pitch = 1.0


func _shard_color_of(value: State) -> Color:
	match value:
		State.BLUE:
			return blue_shard_color
		State.RED:
			return red_shard_color
	return neutral_shard_color


func _crack_frame_of(value: int) -> int:
	if value >= max_shots:
		return 0
	var last: int = _cracks.hframes - 1
	return clampi(ceili((max_shots - value) * last / float(max_shots)), 1, last)


func _on_body_entered(body: Node) -> void:
	if body is Flipper:
		_reset_chain()
	if body.has_method(&"on_ball_contact"):
		body.call(&"on_ball_contact", self)
