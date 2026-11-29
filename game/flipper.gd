class_name Flipper
extends AnimatableBody2D

const SfxScript := preload("res://audio/sfx.gd")
const TooltipScript := preload("res://ui/tooltip.gd")

enum Facing { LEFT, RIGHT }

@export var side: Facing = Facing.LEFT
@export var action: StringName = &"flipper_left"
@export_range(-90.0, 90.0, 1.0, "degrees") var rest_angle: float = 30.0
@export_range(-90.0, 90.0, 1.0, "degrees") var up_angle: float = -30.0
@export_range(0.0, 5000.0, 10.0, "suffix:°/s") var angular_speed: float = 1200.0
@export var ball_color: Ball.State = Ball.State.BLUE

var _sign: float = 1.0
var _stroke: bool = false
var _stroke_used: bool = false
var _held: bool = false

@onready var _sprite: Sprite2D = $Sprite2D
@onready var _sfx: SfxScript = get_node(^"/root/Sfx")
@onready var _shape: CollisionPolygon2D = $CollisionPolygon2D
@onready var _tooltip: TooltipScript = get_node(^"/root/Tooltip")


func _ready() -> void:
	_sprite.hframes = 2
	_sprite.frame = 1 if ball_color == Ball.State.RED else 0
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
	_tooltip.attach(self, _describe)


func _physics_process(delta: float) -> void:
	if Engine.time_scale == 0.0:
		return
	var up: float = deg_to_rad(up_angle * _sign)
	var pressed: bool = Input.is_action_pressed(action)
	if pressed and not _held:
		_sfx.play(&"flipper")
		_stroke = true
		_stroke_used = false
	_held = pressed
	if not pressed or is_equal_approx(rotation, up):
		_stroke = false
	var target: float = up if pressed else deg_to_rad(rest_angle * _sign)
	rotation = move_toward(rotation, target, deg_to_rad(angular_speed) * delta)


func on_ball_touching(ball: Ball) -> void:
	if _stroke and not _stroke_used:
		_stroke_used = true
		ball.take_shot(ball_color)


func on_ball_contact(ball: Ball) -> void:
	ball.reset_chain()


func _describe() -> String:
	var hit: String = "Hit: ball turns %s, -1 shot" % TooltipScript.state_name(ball_color)

	return TooltipScript.title("FLIPPER") + hit
