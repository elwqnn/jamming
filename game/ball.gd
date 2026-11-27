class_name Ball
extends RigidBody2D

enum State { NEUTRAL, BLUE, RED }

@export var neutral_texture: Texture2D
@export var blue_texture: Texture2D
@export var red_texture: Texture2D

var state: State = State.NEUTRAL:
	set(value):
		state = value
		_sprite.texture = _texture_of(value)

var _spawn_point: Vector2
var _launch_velocity: Vector2
var _launch_pending: bool = false

@onready var _sprite: Sprite2D = $Sprite2D


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func respawn(at: Vector2) -> void:
	_launch_pending = false
	freeze = true
	_spawn_point = at
	global_transform = Transform2D(0.0, at)
	linear_velocity = Vector2.ZERO
	angular_velocity = 0.0
	state = State.NEUTRAL


func launch(velocity: Vector2) -> void:
	_launch_velocity = velocity
	_launch_pending = true
	freeze = false


func _integrate_forces(body_state: PhysicsDirectBodyState2D) -> void:
	if _launch_pending:
		_launch_pending = false
		body_state.transform = Transform2D(0.0, _spawn_point)
		body_state.linear_velocity = _launch_velocity
		body_state.angular_velocity = 0.0


func _texture_of(value: State) -> Texture2D:
	match value:
		State.BLUE:
			return blue_texture
		State.RED:
			return red_texture
	return neutral_texture


func _on_body_entered(body: Node) -> void:
	if body.has_method(&"on_ball_contact"):
		body.call(&"on_ball_contact", self)
