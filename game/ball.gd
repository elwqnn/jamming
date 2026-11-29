class_name Ball
extends RigidBody2D

const SfxScript := preload("res://audio/sfx.gd")
const SEMITONE: float = pow(2.0, 1.0 / 12.0)
const NEUTRAL_COLOR := Color(0.92156863, 1, 0.83137256)
const BLUE_COLOR := Color(0.3254902, 0.6039216, 0.85882354)
const RED_COLOR := Color(0.83137256, 0.06666667, 0.18039216)
const SPRITE_SIZE: float = 12.0
const TooltipScript := preload("res://ui/tooltip.gd")

signal broken(at: Vector2, color: Color)
signal counters_changed
signal split_off(twin: Ball)

enum State { NEUTRAL, BLUE, RED }


class Group:
	var balls: Array[Ball] = []
	var chips: int = 0
	var mult: float = 1.0


@export var type: BallType:
	set(value):
		type = value
		if is_node_ready():
			_apply_texture()
@export_color_no_alpha var neutral_shard_color: Color = NEUTRAL_COLOR
@export var chain_timeout: float = 0.5
@export var chain_pitch_max: float = 2.0
@export var split_angle: float = 40.0

var state: State = State.NEUTRAL:
	set(value):
		state = value
		if _trail:
			_trail.color = color_of(value)

var shots: int = 0:
	set(value):
		shots = value
		_cracks.frame = _crack_frame_of(value)

var group: Group

var chips: int:
	get:
		return group.chips
	set(value):
		group.chips = value
		_emit_counters()

var mult: float:
	get:
		return group.mult
	set(value):
		group.mult = value
		_emit_counters()

var max_shots: int:
	get:
		return type.max_shots

var velocity_factor: float:
	get:
		return type.velocity_factor

var decrement_on_bounce: float:
	get:
		return type.decrement_on_bounce

var generation: int = 0

var used_once: Dictionary[String, bool] = {}

var _spawn_point: Vector2
var _launch_velocity: Vector2
var _launch_pending: bool = false
var _chain_pitch: float = 1.0
var _last_scoring_ms: int = 0
var _velocity_factor: float
var _decrement_on_bounce: float

@onready var _sprite: Sprite2D = $Sprite2D
@onready var _cracks: Sprite2D = $Cracks
@onready var _trail: CPUParticles2D = $Trail
@onready var _sfx: SfxScript = get_node(^"/root/Sfx")
@onready var shape: CollisionShape2D = $CollisionShape2D
@onready var _tooltip: TooltipScript = get_node(^"/root/Tooltip")


static func color_of(value: State) -> Color:
	match value:
		State.BLUE:
			return BLUE_COLOR

		State.RED:
			return RED_COLOR

	return NEUTRAL_COLOR


func _init() -> void:
	_join(Group.new())


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	_apply_texture()
	shots = max_shots
	_trail.color = color_of(state)
	_tooltip.attach(self, _describe)


func respawn(at: Vector2) -> void:
	park(at)
	state = State.NEUTRAL
	shots = max_shots
	generation = 0
	_join(Group.new())
	_emit_counters()
	used_once.clear()
	reset_chain()


func park(at: Vector2) -> void:
	_launch_pending = false
	freeze = true
	_trail.emitting = false
	_spawn_point = at
	global_transform = Transform2D(0.0, at)
	linear_velocity = Vector2.ZERO
	angular_velocity = 0.0
	_velocity_factor = velocity_factor
	_decrement_on_bounce = decrement_on_bounce


func can_split() -> bool:
	return generation < type.max_generations


func split() -> void:
	if not can_split():
		return
	generation += 1
	var half: float = deg_to_rad(split_angle) / 2.0
	var velocity: Vector2 = linear_velocity
	var gap: float = (shape.shape as CircleShape2D).radius * 2.0
	var twin := duplicate(DUPLICATE_SCRIPTS | DUPLICATE_USE_INSTANTIATION) as Ball
	twin._join(group)
	twin.generation = generation
	twin.used_once = used_once.duplicate()
	twin._velocity_factor = _velocity_factor
	twin._decrement_on_bounce = _decrement_on_bounce
	twin.position = position + velocity.normalized().rotated(-PI / 2.0) * gap
	twin.linear_velocity = velocity.rotated(-half)
	twin.ready.connect(twin._copy_look.bind(state), CONNECT_ONE_SHOT)
	shots = max_shots
	linear_velocity = velocity.rotated(half)
	get_parent().add_child.call_deferred(twin)
	split_off.emit(twin)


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
	broken.emit(global_position, neutral_shard_color)


func _physics_process(_delta: float) -> void:
	_trail.emitting = not freeze and visible
	if freeze or Engine.time_scale == 0.0:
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
	if now - _last_scoring_ms > chain_timeout * 1000.0:
		reset_chain()
	_last_scoring_ms = now
	_sfx.play(id, _chain_pitch)
	_chain_pitch = minf(_chain_pitch * SEMITONE, chain_pitch_max)


func _join(to: Group) -> void:
	group = to
	group.balls.append(self)


func _emit_counters() -> void:
	for ball: Ball in group.balls:
		ball.counters_changed.emit()


func _describe() -> String:
	if not freeze or not visible:
		return ""

	var lines: PackedStringArray = []

	if not type.description.is_empty():
		lines.append(type.description)

	lines.append("Shots: %d" % max_shots)
	if type.max_generations > 0:
		lines.append("Splits: %d" % type.max_generations)

	var drain: String = Action.describe_all(type.drain)

	if not drain.is_empty():
		lines.append("Drain: %s" % drain)

	return TooltipScript.title(type.title) + "\n".join(lines)


func _copy_look(color: State) -> void:
	state = color


func reset_chain() -> void:
	_chain_pitch = 1.0


func _apply_texture() -> void:
	var texture: Texture2D = type.texture
	var frame_size: int = texture.get_height()

	_sprite.texture = texture
	_sprite.hframes = texture.get_width() / frame_size
	_sprite.scale = Vector2.ONE * SPRITE_SIZE / frame_size


func _crack_frame_of(value: int) -> int:
	if value >= max_shots:
		return 0
	var last: int = _cracks.hframes - 1
	return clampi(ceili((max_shots - value) * last / float(max_shots)), 1, last)


func _on_body_entered(body: Node) -> void:
	if body.has_method(&"on_ball_contact"):
		body.call(&"on_ball_contact", self)
