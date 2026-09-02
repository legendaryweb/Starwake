extends Control
class_name PieMenu

## Pinned command cluster. Emits order signals for Coder2. Does not move escorts.

var _hold: Button
var _flank: Button
var _attack: Button


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(280, 180)
	size = Vector2(280, 180)
	set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	offset_left = -140.0
	offset_right = 140.0
	offset_top = -300.0
	offset_bottom = -120.0
	visible = false
	_hold = _wedge("HOLD", Vector2(92, 8))
	_flank = _wedge("FLANK", Vector2(8, 86))
	_attack = _wedge("ATTACK", Vector2(176, 86))
	_hold.pressed.connect(func(): SW.order_hold.emit())
	_flank.pressed.connect(func(): SW.order_flank.emit())
	_attack.pressed.connect(func(): SW.order_attack.emit())


func _wedge(text: String, pos: Vector2) -> Button:
	var b := Button.new()
	b.text = text
	b.position = pos
	b.size = Vector2(96, 36)
	b.modulate = Palette.AMBER
	b.mouse_filter = Control.MOUSE_FILTER_STOP
	b.focus_mode = Control.FOCUS_NONE
	add_child(b)
	return b
