extends Node2D

const SfxScript := preload("res://audio/sfx.gd")
const RunScript := preload("res://game/run.gd")

@export var launch_speed_min: float = 440.0
@export var launch_speed_max: float = 540.0
@export var bounds: Rect2 = Rect2(100, 0, 120, 180)
@export var ball_types: Array[BallType] = []

@onready var ball: Ball = $Ball
@onready var start_point: Marker2D = $StartPoint
@onready var drain: Area2D = $Drain
@onready var shards: CPUParticles2D = $Shards
@onready var _sfx: SfxScript = get_node(^"/root/Sfx")
@onready var _run: RunScript = get_node(^"/root/Run")


func _ready() -> void:
	drain.body_entered.connect(_on_drain_body_entered)
	ball.broken.connect(_on_ball_broken)
	shards.finished.connect(ball.show)
	_respawn()


func _physics_process(_delta: float) -> void:
	if not ball.visible:
		return
	if ball.freeze:
		if Input.is_action_just_pressed(&"launch"):
			ball.launch(Vector2.UP * randf_range(launch_speed_min, launch_speed_max))
	elif not bounds.has_point(ball.global_position):
		_drain()


func _drain() -> void:
	if ball.freeze:
		return
	for action: BumperAction in ball.type.drain:
		action.apply(ball, _run)
	_end_ball()


func _end_ball() -> void:
	_run.score += ball.ball_score()
	_respawn()


func _respawn() -> void:
	if not ball_types.is_empty():
		ball.type = ball_types.pick_random()
	ball.respawn(start_point.global_position)


func _on_drain_body_entered(body: Node2D) -> void:
	if body == ball and not ball.freeze:
		_drain.call_deferred()


func _on_ball_broken(at: Vector2, color: Color) -> void:
	_sfx.play(&"break")
	shards.global_position = at
	shards.color = color
	shards.restart()
	if not ball.freeze:
		_end_ball()
	ball.hide()
