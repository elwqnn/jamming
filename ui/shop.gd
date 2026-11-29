extends Control

const RunScript := preload("res://game/run.gd")
const TooltipScript := preload("res://ui/tooltip.gd")

signal next_pressed

@export var bumper_pool: Array[BumperType] = []
@export var ball_pool: Array[BallType] = []
@export var offer_count: int = 2
@export var pack_size: int = 3
@export var inventory_size: int = 3
@export var bumper_price: int = 6
@export var cherry_price: int = 10
@export var lemon_price: int = 8
@export var ball_pack_price: int = 4
@export var bumper_pack_price: int = 5
@export var cherry_icon: Texture2D
@export var lemon_icon: Texture2D
@export var icon_max_width: int = 24
@export var drag_size: float = 24.0

var _bumpers: Array[BumperType] = []
var _fruits: Array[StringName] = []
var _bundles: Array[StringName] = []
var has_room: Callable = func() -> bool: return true

@onready var _run: RunScript = get_node(^"/root/Run")
@onready var _tooltip: TooltipScript = get_node(^"/root/Tooltip")
@onready var _box: Control = $Box
@onready var _title: Label = $Box/Top/Title
@onready var _inventory: Control = $Box/Top/Inventory
@onready var _bumper_items: Control = $Box/Sections/Bumpers/Box/Items
@onready var _fruit_items: Control = $Box/Sections/Fruits/Box/Items
@onready var _bundle_items: Control = $Box/Bundles/Box/Items
@onready var _next: Button = $Box/Next
@onready var _pick: Control = $Pick
@onready var _pick_title: Label = $Pick/Title
@onready var _pick_items: Control = $Pick/Items
@onready var _cancel: Button = $Pick/Cancel


func _ready() -> void:
	_next.pressed.connect(next_pressed.emit)
	_cancel.pressed.connect(_close_pick)
	_refresh()


func focus() -> void:
	_next.grab_focus()


func restock() -> void:
	_bumpers.clear()
	_fruits.clear()
	for i: int in offer_count:
		_bumpers.append(bumper_pool.pick_random())
		_fruits.append([&"cherry", &"lemon"].pick_random())
	_bundles = [&"balls", &"bumpers"]
	_close_pick()


func _refresh() -> void:
	_title.text = "SHOP $%d" % _run.money
	for items: Control in [_inventory, _bumper_items, _fruit_items, _bundle_items]:
		_clear(items)
	for i: int in _run.fruits.size():
		var fruit: StringName = _run.fruits[i]
		_add(_inventory, _fruit_icon(fruit), "", fruit == &"lemon" and _run.deck.size() <= 1, _use_fruit.bind(i), _fruit_tip.bind(fruit))
	var full: bool = not has_room.call()
	for i: int in _bumpers.size():
		var button: Button = _add(_bumper_items, _icon(_bumpers[i]), "$%d" % bumper_price, _run.money < bumper_price or full, Callable(), _drag_tip.bind(_bumpers[i]))
		_draggable(button, _bumpers[i], _buy_bumper.bind(i))
	for i: int in _fruits.size():
		var price: int = _fruit_price(_fruits[i])
		_add(_fruit_items, _fruit_icon(_fruits[i]), "$%d" % price, _run.money < price or _run.fruits.size() >= inventory_size, _buy_fruit.bind(i), _fruit_tip.bind(_fruits[i]))
	for i: int in _bundles.size():
		var price: int = _pack_price(_bundles[i])
		_add(_bundle_items, null, "%s $%d" % [String(_bundles[i]).to_upper(), price], _run.money < price or full and _bundles[i] == &"bumpers", _buy_pack.bind(i), Callable())


func _clear(items: Control) -> void:
	for child: Node in items.get_children():
		items.remove_child(child)
		child.queue_free()


func _add(items: Control, icon: Texture2D, text: String, disabled: bool, on_press: Callable, tip: Callable) -> Button:
	var button := Button.new()
	button.icon = icon
	button.text = text
	button.disabled = disabled
	if icon:
		button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		button.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		button.add_theme_constant_override(&"icon_max_width", icon_max_width)
	if on_press.is_valid():
		button.pressed.connect(on_press)
	items.add_child(button)
	if tip.is_valid():
		_tooltip.attach(button, tip)
	return button


func _draggable(button: Button, type: BumperType, take: Callable) -> void:
	button.set_drag_forwarding(_drag.bind(button, type, take), Callable(), Callable())


func _drag(_at: Vector2, button: Button, type: BumperType, take: Callable) -> Variant:
	if button.disabled:
		return null
	var preview := TextureRect.new()
	preview.texture = _icon(type)
	preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview.size = Vector2.ONE * drag_size
	preview.position = -preview.size / 2.0
	var holder := Control.new()
	holder.add_child(preview)
	button.set_drag_preview(holder)
	return {"bumper": type, "take": take}


func _icon(item: Resource) -> Texture2D:
	var icon := AtlasTexture.new()
	icon.atlas = item.get(&"texture")
	icon.region = Rect2(0.0, 0.0, icon.atlas.get_height(), icon.atlas.get_height())
	return icon


func _tip(item: Resource) -> String:
	if item is BallType:
		return TooltipScript.title((item as BallType).title) + (item as BallType).description
	var type: BumperType = item
	var effects: Dictionary = {Ball.State.BLUE: type.blue, Ball.State.RED: type.red, Ball.State.NEUTRAL: type.neutral}
	var lines: PackedStringArray = []
	for color: Ball.State in effects:
		var effect: BumperEffect = effects[color]
		if effect and not effect.describe().is_empty():
			lines.append("%s: %s" % [TooltipScript.state_name(color), effect.describe()])
	return TooltipScript.title(type.title) + "\n".join(lines)


func _drag_tip(item: Resource) -> String:
	return _tip(item) + ("\nDrag it on the board" if has_room.call() else "\nThe board is full")


func _fruit_icon(fruit: StringName) -> Texture2D:
	return cherry_icon if fruit == &"cherry" else lemon_icon


func _fruit_price(fruit: StringName) -> int:
	return cherry_price if fruit == &"cherry" else lemon_price


func _fruit_tip(fruit: StringName) -> String:
	return "CHERRY: copy a ball" if fruit == &"cherry" else "LEMON: remove a ball"


func _pack_price(pack: StringName) -> int:
	return ball_pack_price if pack == &"balls" else bumper_pack_price


func _buy_bumper(i: int) -> bool:
	if i >= _bumpers.size() or _run.money < bumper_price:
		return false
	_bumpers.remove_at(i)
	_run.money -= bumper_price
	_refresh()
	focus()
	return true


func _buy_fruit(i: int) -> void:
	if i >= _fruits.size() or _run.money < _fruit_price(_fruits[i]) or _run.fruits.size() >= inventory_size:
		return
	var fruit: StringName = _fruits.pop_at(i)
	_run.fruits.append(fruit)
	_run.money -= _fruit_price(fruit)
	_refresh()
	focus()


func _buy_pack(i: int) -> void:
	if i >= _bundles.size() or _run.money < _pack_price(_bundles[i]) or _bundles[i] == &"bumpers" and not has_room.call():
		return
	var pack: StringName = _bundles.pop_at(i)
	_run.money -= _pack_price(pack)
	var pool: Array = ball_pool if pack == &"balls" else bumper_pool
	var choices: Array[Resource] = []
	for n: int in pack_size:
		choices.append(pool.pick_random())
	_open_pick("DRAG 1 ON THE BOARD" if pack == &"bumpers" else "PICK 1", choices, _take.bind(choices), false)


func _take(i: int, choices: Array[Resource]) -> void:
	if choices[i] is BallType:
		_run.deck.append(choices[i])
	_close_pick()


func _use_fruit(i: int) -> void:
	if i >= _run.fruits.size() or (_run.fruits[i] == &"lemon" and _run.deck.size() <= 1):
		return
	var choices: Array[Resource] = []
	choices.assign(_run.deck)
	_open_pick("PICK A BALL", choices, _apply_fruit.bind(i), true)


func _apply_fruit(ball: int, i: int) -> void:
	if i >= _run.fruits.size() or ball >= _run.deck.size():
		return
	if _run.fruits[i] == &"cherry":
		_run.deck.insert(ball + 1, _run.deck[ball])
	elif _run.deck.size() > 1:
		_run.deck.remove_at(ball)
	else:
		return
	_run.fruits.remove_at(i)
	_close_pick()


func _open_pick(title: String, choices: Array[Resource], on_pick: Callable, can_cancel: bool) -> void:
	_box.hide()
	_pick.show()
	_pick_title.text = title
	_cancel.visible = can_cancel
	_clear(_pick_items)
	for i: int in choices.size():
		if choices[i] is BumperType:
			_draggable(_add(_pick_items, _icon(choices[i]), "", false, Callable(), _drag_tip.bind(choices[i])), choices[i], _take_bumper)
		else:
			_add(_pick_items, _icon(choices[i]), "", false, on_pick.bind(i), _tip.bind(choices[i]))
	if _pick_items.get_child_count() > 0:
		(_pick_items.get_child(0) as Control).grab_focus()


func _take_bumper() -> bool:
	if not _pick.visible:
		return false
	_close_pick()
	return true


func _close_pick() -> void:
	_pick.hide()
	_box.show()
	_refresh()
	focus()
