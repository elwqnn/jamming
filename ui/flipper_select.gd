extends Control

const RunScript := preload("res://game/run.gd")

signal picked

@export var types: Array[FlipperType] = []

@onready var _run: RunScript = get_node(^"/root/Run")
@onready var _items: GridContainer = $Box/Items


func _ready() -> void:
	for type: FlipperType in types:
		var button := Button.new()
		button.text = type.title.to_upper()
		button.focus_entered.connect(_preview.bind(type))
		button.mouse_entered.connect(_preview.bind(type))
		button.pressed.connect(_pick.bind(type))
		_items.add_child(button)
		var text := RichTextLabel.new()
		text.theme_type_variation = &"TipText"
		text.bbcode_enabled = true
		text.fit_content = true
		text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		text.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		text.mouse_filter = Control.MOUSE_FILTER_IGNORE
		text.text = type.describe()
		_items.add_child(text)


func focus() -> void:
	(_items.get_child(0) as Control).grab_focus()


func _preview(type: FlipperType) -> void:
	_run.flippers = type


func _pick(type: FlipperType) -> void:
	_run.flippers = type
	picked.emit()
