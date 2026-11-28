class_name Bumper
extends StaticBody2D

const SfxScript := preload("res://audio/sfx.gd")
const RunScript := preload("res://game/run.gd")

signal hit(ball: Ball)

@export var type: BumperType
@export var kick_speed: float = 375.0
@export var bounce_scale: float = 1.25
@export_range(0.01, 1.0, 0.01, "suffix:s") var bounce_time: float = 0.1

var last_color: Ball.State = Ball.State.NEUTRAL:
	set(value):
		last_color = value
		if type and type.hframes > 1:
			_sprite.frame = value

var _tween: Tween

@onready var _sprite: Sprite2D = $Sprite2D
@onready var _animated: AnimatedSprite2D = $AnimatedSprite2D
@onready var _shape: CollisionShape2D = $CollisionShape2D
@onready var _sfx: SfxScript = get_node(^"/root/Sfx")
@onready var _run: RunScript = get_node(^"/root/Run")


func _ready() -> void:
	_animated.visible = false
	if not type:
		return
	_sprite.texture = type.texture
	_sprite.hframes = type.hframes
	(_shape.shape as CircleShape2D).radius = type.radius
	if type.frames:
		_sprite.visible = false
		_animated.visible = true
		_animated.sprite_frames = type.frames
		_animated.animation_finished.connect(_on_animation_finished)
		_animated.play(&"idle")


func on_ball_contact(ball: Ball) -> void:
	var color: Ball.State = ball.state
	var normal: Vector2 = (ball.global_position - global_position).normalized()
	ball.linear_velocity = normal * maxf(kick_speed, ball.linear_velocity.length())
	_sfx.play(&"bumper")
	_bounce()
	if _animated.visible:
		_animated.play(&"hit")
		_animated.frame = 0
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
	for action: Action in effect.actions:
		if action:
			action.apply(ball, _run)


func _on_animation_finished() -> void:
	if _animated.animation == &"hit":
		_animated.play(&"idle")


func _bounce() -> void:
	var visual: Node2D = _animated if _animated.visible else _sprite
	if _tween:
		_tween.kill()
	visual.scale = Vector2.ONE
	_tween = create_tween()
	var half: float = bounce_time / 2.0
	_tween.tween_property(visual, ^"scale", Vector2.ONE * bounce_scale, half)
	_tween.tween_property(visual, ^"scale", Vector2.ONE, half)
