extends Node2D

const SfxScript := preload("res://audio/sfx.gd")
const RunScript := preload("res://game/run.gd")
const SettingsScript := preload("res://game/settings.gd")
const BurstScript := preload("res://game/burst.gd")
const BumperScene := preload("res://game/bumper.tscn")
const ROOM_STEP: int = 3

signal round_ended(won: bool)
signal stop_ended

@export var launch_speed_min: float = 660.0
@export var launch_speed_max: float = 810.0
@export var bounds: Rect2 = Rect2(150, 0, 180, 270)
@export_range(0.0, 1.0, 0.01, "suffix:s") var break_stop: float = 0.08
@export_range(0.0, 1.0, 0.01, "suffix:s") var split_stop: float = 0.05
@export_range(0.0, 1.0, 0.01, "suffix:s") var round_end_stop: float = 0.15
@export var stage_ramps: Array[Gradient] = []
@export_range(0.0, 5.0, 0.01, "suffix:s") var ramp_time: float = 1.0
@export var plunger_kick: float = 4.0
@export_range(0.0, 1.0, 0.01, "suffix:s") var plunger_time: float = 0.25
@export var bumper_area: Rect2 = Rect2(156, 6, 147, 165)
@export var bumper_radius: float = 12.0
@export var wall_gap: float = 12.0
@export var dead_zone: float = 12.0
@export var max_bumpers: int = 5
@export_color_no_alpha var dead_zone_color: Color = Color("#ff306c")

var launch_enabled: bool = true
var placed: Array[Bumper] = []
var _over: bool = false
var _stop: SceneTreeTimer
var _ramp_from := GradientTexture1D.new()
var _ramp_tween: Tween
var _plunger_tween: Tween

@onready var ball: Ball = $Ball
@onready var start_point: Marker2D = $StartPoint
@onready var drain: Area2D = $Drain
@onready var shards: BurstScript = $Shards
@onready var _background: ShaderMaterial = $Background.material
@onready var _ramp: GradientTexture1D = _background.get_shader_parameter(&"color_ramp")
@onready var drain_burst: BurstScript = $Drain/Burst
@onready var _plunger: Sprite2D = $Plunger
@onready var _plunger_rest: Vector2 = _plunger.position
@onready var _zones: Node2D = $DeadZones
@onready var _sfx: SfxScript = get_node(^"/root/Sfx")
@onready var _run: RunScript = get_node(^"/root/Run")
@onready var _settings: SettingsScript = get_node(^"/root/Settings")


func _ready() -> void:
	drain.body_entered.connect(_on_drain_body_entered)
	_background.set_shader_parameter(&"color_ramp_from", _ramp_from)
	_show_stage(0.0)
	_track(ball)
	_respawn()
	_zones.draw.connect(_draw_zones)
	show_dead_zones(false)


func can_place(at: Vector2) -> bool:
	if not bumper_area.has_point(at):
		return false
	for node: Node in get_children():
		if node is Bumper and (node as Bumper).global_position.distance_to(at) < bumper_radius * 2.0 + dead_zone:
			return false
	var shape := CircleShape2D.new()
	shape.radius = bumper_radius + wall_gap
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = shape
	query.transform = Transform2D(0.0, at)
	return get_world_2d().direct_space_state.intersect_shape(query, 1).is_empty()


func has_room() -> bool:
	if placed.size() >= max_bumpers:
		return false
	for y: int in range(int(bumper_area.position.y), int(bumper_area.end.y), ROOM_STEP):
		for x: int in range(int(bumper_area.position.x), int(bumper_area.end.x), ROOM_STEP):
			if can_place(Vector2(x, y)):
				return true
	return false


func place_bumper(type: BumperType, at: Vector2) -> Bumper:
	var bumper := BumperScene.instantiate() as Bumper
	bumper.type = type
	bumper.position = to_local(at)
	add_child(bumper)
	move_child(bumper, ball.get_index())
	placed.append(bumper)
	return bumper


func show_dead_zones(on: bool) -> void:
	_zones.visible = on
	_zones.queue_redraw()


func _draw_zones() -> void:
	for node: Node in get_children():
		if node is Bumper:
			_zones.draw_arc(_zones.to_local((node as Bumper).global_position), bumper_radius + dead_zone, 0.0, TAU, 64, dead_zone_color)


func _show_stage(time: float) -> void:
	if stage_ramps.is_empty():
		return
	var ramp: Gradient = stage_ramps[(_run.stage - 1) % stage_ramps.size()]
	if ramp == _ramp.gradient and time > 0.0:
		return
	_ramp_from.gradient = _ramp.gradient
	_ramp.gradient = ramp
	if _ramp_tween:
		_ramp_tween.kill()
	_background.set_shader_parameter(&"ramp_blend", 0.0 if time > 0.0 else 1.0)
	if time > 0.0:
		_ramp_tween = create_tween()
		_ramp_tween.tween_property(_background, ^"shader_parameter/ramp_blend", 1.0, time)


func _notification(what: int) -> void:
	if not _stop:
		return
	match what:
		NOTIFICATION_PAUSED:
			Engine.time_scale = 1.0
		NOTIFICATION_UNPAUSED:
			_freeze(true)


func _exit_tree() -> void:
	if _stop:
		_stop = null
		Engine.time_scale = 1.0
		PhysicsServer2D.set_active(not get_tree().paused)


func hit_stop(time: float) -> bool:
	if time <= 0.0 or not _settings.shake:
		return false
	if not _stop or _stop.time_left < time:
		_stop = get_tree().create_timer(time, false, false, true)
		_stop.timeout.connect(_end_stop.bind(_stop))
	_freeze(true)
	return true


func _end_stop(timer: SceneTreeTimer) -> void:
	if timer != _stop:
		return
	_stop = null
	_freeze(false)
	stop_ended.emit()


func _freeze(on: bool) -> void:
	Engine.time_scale = 0.0 if on else 1.0
	PhysicsServer2D.set_active(not on)


func _physics_process(_delta: float) -> void:
	if _stop:
		return
	if not _playing():
		if launch_enabled and ball.visible and Input.is_action_just_pressed(&"launch"):
			ball.launch(Vector2.UP * randf_range(launch_speed_min, launch_speed_max))
			_kick_plunger()
		return
	if Input.is_action_just_pressed(&"reset_ball"):
		_unstick()
		return
	for b: Ball in ball.group.balls.duplicate():
		if not b.freeze and b.is_inside_tree() and not bounds.has_point(b.global_position):
			_drain(b)


func _unstick() -> void:
	for b: Ball in ball.group.balls.duplicate():
		if b != ball:
			b.freeze = true
			b.group.balls.erase(b)
			b.queue_free()
	ball.restart(start_point.global_position)
	ball.show()


func _kick_plunger() -> void:
	if _plunger_tween:
		_plunger_tween.kill()
	_plunger.position = _plunger_rest + Vector2.UP * plunger_kick
	_plunger_tween = create_tween()
	_plunger_tween.tween_property(_plunger, ^"position", _plunger_rest, plunger_time).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func start_round() -> void:
	_run.start_round()
	_respawn()
	_show_stage(ramp_time)


func _track(b: Ball) -> void:
	b.broken.connect(_on_ball_broken.bind(b))
	b.split_off.connect(_on_split_off)


func _on_split_off(twin: Ball) -> void:
	_track(twin)
	hit_stop(split_stop)


func _playing() -> bool:
	return ball.group.balls.any(func(b: Ball) -> bool: return not b.freeze)


func _drain(b: Ball, at_drain: bool = false) -> void:
	if b.freeze:
		return
	if at_drain:
		drain_burst.fire(b.global_position, Ball.color_of(b.state), Vector2.UP)
	FloatingText.spawn(self, b.global_position, Action.apply_all(b.type.drain, b, b.shape, _run))
	if _end_ball(b) and _over:
		_end_round()


func _end_ball(b: Ball) -> bool:
	if b == ball:
		ball.park(start_point.global_position)
		ball.hide()
	else:
		b.freeze = true
		b.group.balls.erase(b)
		b.queue_free()
	if _playing():
		return false
	_run.score += ball.ball_score()
	_over = _run.score >= _run.goal_of(_run.stage) or _run.launches_left <= 0 or _run.draw_pile.is_empty()
	if not _over:
		_respawn()
	return true


func _end_round() -> void:
	if hit_stop(round_end_stop):
		await stop_ended
	round_ended.emit(_run.score >= _run.goal_of(_run.stage))


func _respawn() -> void:
	if not _run.draw_pile.is_empty():
		ball.type = _run.draw()
		_run.launches_left -= 1
	ball.respawn(start_point.global_position)
	ball.show()
	for node: Node in get_children():
		if node is Bumper:
			(node as Bumper).last_color = Ball.State.NEUTRAL


func _on_drain_body_entered(body: Node2D) -> void:
	if body is Ball and not (body as Ball).freeze:
		_drain.call_deferred(body, true)


func _on_ball_broken(at: Vector2, color: Color, b: Ball) -> void:
	if b.freeze:
		return
	_sfx.play(&"break")
	hit_stop(break_stop)
	var burst: CPUParticles2D = shards.fire(at, color, Vector2.RIGHT)
	if _end_ball(b):
		ball.hide()
		burst.finished.connect(_end_round if _over else ball.show, CONNECT_ONE_SHOT)
