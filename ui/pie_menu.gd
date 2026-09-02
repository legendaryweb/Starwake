extends Control
class_name PieMenu

## Command orders for the selected escort. Sits below the cursor so the
## first LMB can still ray-pick a drone in 3D.

var _hold: Button
var _flank: Button
var _attack: Button


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(280, 180)
	size = Vector2(280, 180)
	visible = false
	_hold = _wedge("HOLD", Vector2(90, 8))
	_flank = _wedge("FLANK", Vector2(8, 86))
	_attack = _wedge("ATTACK", Vector2(172, 86))
	_hold.pressed.connect(func(): SW.order_hold.emit())
	_flank.pressed.connect(func(): SW.order_flank.emit())
	_attack.pressed.connect(func(): SW.order_attack.emit())


func position_at(cursor: Vector2) -> void:
	position = cursor + Vector2(-size.x * 0.5, 28)


func _wedge(text: String, pos: Vector2) -> Button:
	var b := Button.new()
	b.text = text
	b.position = pos
	b.size = Vector2(96, 36)
	b.modulate = Palette.AMBER
	b.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(b)
	return b
