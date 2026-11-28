class_name Bumper
extends StaticBody2D

const SfxScript := preload("res://audio/sfx.gd")

signal hit(ball: Ball)

@export var kick_speed: float = 250.0
@export var bounce_scale: float = 1.25
@export_range(0.01, 1.0, 0.01, "suffix:s") var bounce_time: float = 0.1

var _tween: Tween

@onready var _sprite: Sprite2D = $Sprite2D
@onready var _sfx: SfxScript = get_node(^"/root/Sfx")


func on_ball_contact(ball: Ball) -> void:
	var normal: Vector2 = (ball.global_position - global_position).normalized()
	ball.linear_velocity = normal * maxf(kick_speed, ball.linear_velocity.length())
	_sfx.play(&"bumper")
	_bounce()
	hit.emit(ball)


func _bounce() -> void:
	if _tween:
		_tween.kill()
	_sprite.scale = Vector2.ONE
	_tween = create_tween()
	var half: float = bounce_time / 2.0
	_tween.tween_property(_sprite, ^"scale", Vector2.ONE * bounce_scale, half)
	_tween.tween_property(_sprite, ^"scale", Vector2.ONE, half)
