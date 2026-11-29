extends CanvasLayer

const CHIPS_HEX := "74dff2"
const MULT_HEX := "ff306c"
const CHIPS := "[color=#" + CHIPS_HEX + "]CHIPS[/color]"
const MULT := "[color=#" + MULT_HEX + "]MULT[/color]"
const MONEY := "[color=#ffe74c]MONEY[/color]"

@export_range(0.0, 2.0, 0.05, "suffix:s") var delay: float = 0.2
@export var mouse_offset: Vector2 = Vector2(9, 12)
@export var max_width: float = 180.0

var _source: Node
var _text_of: Callable
var _wait: float = 0.0

@onready var _panel: PanelContainer = $Panel
@onready var _label: RichTextLabel = $Panel/Text


static func title(text: String) -> String:
	return "[center][u]%s[/u]\n[/center][font_size=3] \n[/font_size]" % text


static func colored(text: String, color: Color) -> String:
	return "[color=#%s]%s[/color]" % [color.to_html(false), text]


static func state_name(state: Ball.State) -> String:
	return colored(Ball.State.keys()[state], Ball.color_of(state))


func attach(node: Node, text_of: Callable) -> void:
	if node is CollisionObject2D:
		(node as CollisionObject2D).input_pickable = true

	node.mouse_entered.connect(_on_enter.bind(node, text_of))
	node.mouse_exited.connect(_on_exit.bind(node))


func has_target() -> bool:
	return not get_tree().paused and is_instance_valid(_source) and _source.can_process()


func _process(delta: float) -> void:
	if not has_target():
		_panel.hide()
		return

	_wait -= delta
	if _wait > 0.0:
		return

	var text: String = _text_of.call()

	if text.is_empty():
		_panel.hide()
		return

	if text != _label.text:
		_set_text(text)

	_panel.show()
	_place()


func _set_text(text: String) -> void:
	_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	_label.custom_minimum_size.x = 0.0
	_label.text = text
	if _label.get_content_width() > max_width:
		_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_label.custom_minimum_size.x = max_width


func _place() -> void:
	var view: Vector2 = _panel.get_viewport_rect().size
	var at: Vector2 = _panel.get_viewport().get_mouse_position() + mouse_offset

	_panel.reset_size()
	_panel.position = at.min(view - _panel.size)


func _on_enter(node: Node, text_of: Callable) -> void:
	_source = node
	_text_of = text_of
	_wait = delay
	_panel.hide()


func _on_exit(node: Node) -> void:
	if node == _source:
		_source = null
