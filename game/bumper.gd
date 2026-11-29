class_name Bumper
extends StaticBody2D

const SfxScript := preload("res://audio/sfx.gd")
const RunScript := preload("res://game/run.gd")
const AccelerateScript := preload("res://game/effects/accelerate.gd")
const TooltipScript := preload("res://ui/tooltip.gd")

signal hit(ball: Ball)

@export var type: BumperType
@export var kick_speed: float = 250.0
@export var bounce_scale: float = 1.25
@export_range(0.01, 1.0, 0.01, "suffix:s") var bounce_time: float = 0.1

var last_color: Ball.State = Ball.State.NEUTRAL:
	set(value):
		last_color = value
		if type and type.hframes > 1:
			_sprite.frame = value

var _tween: Tween

@onready var _sprite: Sprite2D = $Sprite2D
@onready var _shape: CollisionShape2D = $CollisionShape2D
@onready var _sfx: SfxScript = get_node(^"/root/Sfx")
@onready var _run: RunScript = get_node(^"/root/Run")
@onready var _tooltip: TooltipScript = get_node(^"/root/Tooltip")


func _ready() -> void:
	if type:
		_sprite.texture = type.texture
		_sprite.hframes = type.hframes

	_tooltip.attach(self, _describe)


func on_ball_contact(ball: Ball) -> void:
	var color: Ball.State = ball.state
	var normal: Vector2 = (ball.global_position - global_position).normalized()
	ball.linear_velocity = normal * maxf(kick_speed, ball.linear_velocity.length())
	_sfx.play(&"bumper")
	_bounce()
	_apply(_effect_of(color), color, ball)
	last_color = color
	hit.emit(ball)


func _effect_of(color: Ball.State) -> BumperEffect:
	if not type:
		return null
	match color:
		Ball.State.BLUE:
			return type.blue
		Ball.State.RED:
			return type.red
	return type.neutral


func _apply(effect: BumperEffect, color: Ball.State, ball: Ball) -> void:
	if not effect:
		return
	if effect.on_color_switch and (last_color == Ball.State.NEUTRAL or last_color == color):
		return
	if effect.once_per_ball:
		var key: String = "%d %d" % [get_instance_id(), color]
		if ball.used_once.has(key):
			return
		ball.used_once[key] = true
	for action: BumperAction in effect.actions:
		if action:
			action.apply(ball, _shape, _run)


func _describe() -> String:
	if not type:
		return ""

	var lines: PackedStringArray = []

	for color: Ball.State in [Ball.State.BLUE, Ball.State.RED, Ball.State.NEUTRAL]:
		var effect: BumperEffect = _effect_of(color)
		var text: String = ""
		var marker: String = " "

		if effect:
			text = effect.describe()

		if text.is_empty():
			continue

		if color == last_color:
			marker = ">"

		lines.append("%s%s: %s" % [marker, TooltipScript.state_name(color), text])

	return TooltipScript.title(type.title) + "\n".join(lines)


func _bounce() -> void:
	if _tween:
		_tween.kill()
	_sprite.scale = Vector2.ONE
	_tween = create_tween()
	var half: float = bounce_time / 2.0
	_tween.tween_property(_sprite, ^"scale", Vector2.ONE * bounce_scale, half)
	_tween.tween_property(_sprite, ^"scale", Vector2.ONE, half)
