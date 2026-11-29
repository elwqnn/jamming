extends CanvasLayer

const TooltipScript := preload("res://ui/tooltip.gd")

@export var hotspot: Vector2i = Vector2i(1, 0)
@export var click_scale: float = 1.5
@export_range(0.0, 1.0, 0.01, "suffix:s") var click_time: float = 0.25
@export var hover_scale: float = 1.1
@export var press_scale: float = 0.85
@export_range(0.0, 1.0, 0.01, "suffix:s") var button_time: float = 0.3

var _click: Tween

@onready var _sprite: Sprite2D = $Sprite2D
@onready var _tooltip: TooltipScript = get_node(^"/root/Tooltip")


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	_sprite.offset = -Vector2(hotspot)
	_sprite.hide()
	get_tree().node_added.connect(_on_node_added)


func _process(_delta: float) -> void:
	_sprite.position = get_viewport().get_mouse_position().floor()
	var button := get_viewport().gui_get_hovered_control() as Button
	_sprite.frame = 1 if (button and not button.disabled) or _tooltip.has_target() else 0


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		_sprite.show()
	var click := event as InputEventMouseButton
	if click and click.pressed and click.button_index == MOUSE_BUTTON_LEFT:
		_click = Spring.pop(_sprite, _click, Vector2.ONE * click_scale, Vector2.ONE, click_time).set_ignore_time_scale()


func _notification(what: int) -> void:
	if not is_node_ready():
		return
	if what == NOTIFICATION_WM_MOUSE_EXIT:
		_sprite.hide()
	elif what == NOTIFICATION_WM_MOUSE_ENTER:
		_sprite.show()


func _on_node_added(node: Node) -> void:
	var button := node as Button
	if not button:
		return
	var container := button.get_parent() as Container
	if container and not container.sort_children.is_connected(_settle.bind(button)):
		container.sort_children.connect(_settle.bind(button))
	if button.button_down.is_connected(_press.bind(button)):
		return
	button.pivot_offset_ratio = Vector2(0.5, 0.5)
	var rest: Callable = _rest.bind(button)
	button.mouse_entered.connect(rest)
	button.mouse_exited.connect(rest)
	button.focus_entered.connect(rest)
	button.focus_exited.connect(rest)
	button.button_down.connect(_press.bind(button))
	button.tree_exiting.connect(_on_button_exiting.bind(button))


func _on_button_exiting(button: Button) -> void:
	var container := button.get_parent() as Container
	if container and container.sort_children.is_connected(_settle.bind(button)):
		container.sort_children.disconnect(_settle.bind(button))


func _rest(button: Button) -> void:
	_spring(button, button.scale)


func _press(button: Button) -> void:
	_spring(button, Vector2.ONE * press_scale)


func _settle(button: Button) -> void:
	var tween: Tween = _tween_of(button)
	if not tween or not tween.is_running():
		button.scale = _rest_scale(button)


func _spring(button: Button, from: Vector2) -> void:
	button.set_meta(&"spring", Spring.pop(button, _tween_of(button), from, _rest_scale(button), button_time).set_ignore_time_scale())


func _tween_of(button: Button) -> Tween:
	return button.get_meta(&"spring") if button.has_meta(&"spring") else null


func _rest_scale(button: Button) -> Vector2:
	var up: bool = (button.is_hovered() or button.has_focus()) and not button.disabled
	return Vector2.ONE * (hover_scale if up else 1.0)
