class_name Bumper
extends StaticBody2D

const SfxScript := preload("res://audio/sfx.gd")
const RunScript := preload("res://game/run.gd")
const TooltipScript := preload("res://ui/tooltip.gd")
const BurstScript := preload("res://game/burst.gd")

const SPRITE_SIZE: float = 24.0
const IDLE_FPS: float = 5.0

signal hit(ball: Ball)

@export var type: BumperType
@export var kick_speed: float = 375.0
@export var bounce_scale: float = 1.25
@export_range(0.01, 1.0, 0.01, "suffix:s") var bounce_time: float = 0.3

var last_color: Ball.State = Ball.State.NEUTRAL

var _tween: Tween
var _base_scale: Vector2 = Vector2.ONE
var _idle_time: float = 0.0

@onready var _sprite: Sprite2D = $Sprite2D
@onready var _shape: CollisionShape2D = $CollisionShape2D
@onready var _burst: BurstScript = $Burst
@onready var _sfx: SfxScript = get_node(^"/root/Sfx")
@onready var _run: RunScript = get_node(^"/root/Run")
@onready var _tooltip: TooltipScript = get_node(^"/root/Tooltip")


func _ready() -> void:
	_tooltip.attach(self, _describe)
	if not type or not type.texture:
		return

	SpriteSheet.fit(_sprite, type.texture, SPRITE_SIZE)
	_base_scale = _sprite.scale


func _process(delta: float) -> void:
	_idle_time += delta
	_sprite.frame = int(_idle_time * IDLE_FPS) % _sprite.hframes


func on_ball_contact(ball: Ball) -> void:
	var color: Ball.State = ball.state
	var normal: Vector2 = (ball.global_position - global_position).normalized()
	var radius: float = (_shape.shape as CircleShape2D).radius
	ball.linear_velocity = normal * maxf(kick_speed, ball.linear_velocity.length())
	_sfx.play(&"bumper")
	_bounce()
	_burst.fire(global_position + normal * radius, Ball.color_of(color), normal)
	FloatingText.spawn(get_parent(), global_position, _apply(_effect_of(color), color, ball))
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


func _apply(effect: BumperEffect, color: Ball.State, ball: Ball) -> Array[Array]:
	if not effect:
		return []
	if effect.on_color_switch and (last_color == Ball.State.NEUTRAL or last_color == color):
		return []
	if effect.once_per_ball:
		var key: String = "%d %d" % [get_instance_id(), color]
		if ball.used_once.has(key):
			return []
		ball.used_once[key] = true
	return Action.apply_all(effect.actions, ball, _shape, _run)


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
	_tween = Spring.pop(_sprite, _tween, _base_scale * bounce_scale, _base_scale, bounce_time)
