extends Node2D

const SfxScript := preload("res://audio/sfx.gd")
const RunScript := preload("res://game/run.gd")

signal round_ended(won: bool)

@export var launch_speed_min: float = 660.0
@export var launch_speed_max: float = 810.0
@export var bounds: Rect2 = Rect2(150, 0, 180, 270)

var launch_enabled: bool = true
var _over: bool = false

@onready var ball: Ball = $Ball
@onready var start_point: Marker2D = $StartPoint
@onready var drain: Area2D = $Drain
@onready var shards: CPUParticles2D = $Shards
@onready var _sfx: SfxScript = get_node(^"/root/Sfx")
@onready var _run: RunScript = get_node(^"/root/Run")


func _ready() -> void:
	drain.body_entered.connect(_on_drain_body_entered)
	_track(ball)
	_respawn()


func _physics_process(_delta: float) -> void:
	if not _playing():
		if launch_enabled and ball.visible and Input.is_action_just_pressed(&"launch"):
			_run.launches_left -= 1
			ball.launch(Vector2.UP * randf_range(launch_speed_min, launch_speed_max))
		return
	for b: Ball in ball.group.balls.duplicate():
		if not b.freeze and b.is_inside_tree() and not bounds.has_point(b.global_position):
			_drain(b)


func start_round() -> void:
	_run.start_round()
	_respawn()


func _track(b: Ball) -> void:
	b.broken.connect(_on_ball_broken.bind(b))
	b.split_off.connect(_track)


func _playing() -> bool:
	return ball.group.balls.any(func(b: Ball) -> bool: return not b.freeze)


func _drain(b: Ball) -> void:
	if b.freeze:
		return
	for action: Action in b.type.drain:
		action.apply(b, b.shape, _run)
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
	round_ended.emit(_run.score >= _run.goal_of(_run.stage))


func _respawn() -> void:
	if not _run.draw_pile.is_empty():
		ball.type = _run.draw()
	ball.respawn(start_point.global_position)
	ball.show()
	for node: Node in get_children():
		if node is Bumper:
			(node as Bumper).last_color = Ball.State.NEUTRAL


func _on_drain_body_entered(body: Node2D) -> void:
	if body is Ball and not (body as Ball).freeze:
		_drain.call_deferred(body)


func _on_ball_broken(at: Vector2, color: Color, b: Ball) -> void:
	if b.freeze:
		return
	_sfx.play(&"break")
	var burst: CPUParticles2D = shards
	if shards.emitting:
		burst = shards.duplicate(0) as CPUParticles2D
		add_child(burst)
		burst.finished.connect(burst.queue_free)
	burst.global_position = at
	burst.color = color
	burst.restart()
	if _end_ball(b):
		ball.hide()
		burst.finished.connect(_end_round if _over else ball.show, CONNECT_ONE_SHOT)
