class_name Flipper
extends AnimatableBody2D

const SfxScript := preload("res://audio/sfx.gd")

enum Facing { LEFT, RIGHT }

@export var side: Facing = Facing.LEFT
@export var action: StringName = &"flipper_left"
@export_range(-90.0, 90.0, 1.0, "degrees") var rest_angle: float = 30.0
@export_range(-90.0, 90.0, 1.0, "degrees") var up_angle: float = -30.0
@export_range(0.0, 5000.0, 10.0, "suffix:°/s") var angular_speed: float = 1200.0
@export var ball_color: Ball.State = Ball.State.BLUE

var _sign: float = 1.0

@onready var _sprite: Sprite2D = $Sprite2D
@onready var _sfx: SfxScript = get_node(^"/root/Sfx")
@onready var _shape: CollisionPolygon2D = $CollisionPolygon2D


func _ready() -> void:
	if side == Facing.RIGHT:
		_sign = -1.0
		_sprite.flip_h = true
		_sprite.position.x = -_sprite.position.x
		var points: PackedVector2Array = _shape.polygon
		for i: int in points.size():
			points[i] = Vector2(-points[i].x, points[i].y)
		points.reverse()
		_shape.polygon = points
	rotation = deg_to_rad(rest_angle * _sign)


func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed(action):
		_sfx.play(&"flipper")
	var target: float = up_angle if Input.is_action_pressed(action) else rest_angle
	rotation = move_toward(rotation, deg_to_rad(target * _sign), deg_to_rad(angular_speed) * delta)


func on_ball_contact(ball: Ball) -> void:
	ball.state = ball_color
