extends CanvasLayer
class_name Hud

## Required hook: gear clicks activate speed / escort / gun / grow add-ons
## (not weapon cycling). Pie is shown only after a drone is selected so
## Command-mode LMB can ray-pick in 3D.

var _mode: Label
var _score: Label
var _hint: Label
var _pip: Control
var _pie: PieMenu
var _gear: Dictionary = {}
var _sel: Node


func _ready() -> void:
	layer = 10
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.draw.connect(_draw_glass)
	add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_mode = _label(Vector2(0, 28), 36)
	_mode.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_mode.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_mode.offset_left = 0
	_mode.offset_right = 0
	_mode.offset_top = 22
	_mode.offset_bottom = 70
	root.add_child(_mode)

	_score = _label(Vector2(28, 24), 26)
	_score.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_score.position = Vector2(28, 20)
	_score.size = Vector2(420, 40)
	root.add_child(_score)

	_hint = _label(Vector2(28, 0), 16)
	_hint.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_hint.offset_left = 20
	_hint.offset_right = -20
	_hint.offset_top = -36
	_hint.offset_bottom = -10
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(_hint)

	_add_gear(root)
	_pie = PieMenu.new()
	root.add_child(_pie)

	_pip = Control.new()
	_pip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pip.set_anchors_preset(Control.PRESET_FULL_RECT)
	_pip.draw.connect(_draw_pip)
	root.add_child(_pip)

	SW.score_changed.connect(_refresh)
	SW.mode_changed.connect(func(_f): _refresh())
	SW.gear_changed.connect(_refresh)
	SW.escort_picked.connect(_on_escort_picked)
	SW.escort_deselected.connect(_on_escort_deselected)
	_refresh()


func _add_gear(root: Control) -> void:
	var bar := HBoxContainer.new()
	bar.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	bar.position = Vector2(0, 0)
	bar.offset_left = -270
	bar.offset_right = 270
	bar.offset_top = -92
	bar.offset_bottom = -48
	bar.alignment = BoxContainer.ALIGNMENT_CENTER
	bar.add_theme_constant_override("separation", 12)
	root.add_child(bar)
	for t in ["SPD", "ESC", "GUN", "GROW"]:
		var b := Button.new()
		b.text = t
		b.custom_minimum_size = Vector2(120, 40)
		b.modulate = Color(1.0, 0.62, 0.16, 0.45)
		b.mouse_filter = Control.MOUSE_FILTER_STOP
		b.pressed.connect(_on_gear.bind(t))
		bar.add_child(b)
		_gear[t] = b


func _on_gear(t: String) -> void:
	match t:
		"SPD":
			SW.activate_speed()
		"ESC":
			SW.activate_escort()
		"GUN":
			SW.activate_firepower()
		"GROW":
			SW.activate_growth()


func _on_escort_picked(n: Node) -> void:
	_sel = n
	_refresh()


func _on_escort_deselected() -> void:
	_sel = null
	_refresh()


func _label(pos: Vector2, size_px: int) -> Label:
	var l := Label.new()
	l.position = pos
	l.add_theme_color_override("font_color", Palette.AMBER)
	l.add_theme_font_size_override("font_size", size_px)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _refresh(_a: Variant = null) -> void:
	_mode.text = "FLY" if SW.is_fly() else ("COMMAND" if SW.is_command() else "CURSOR FREE")
	_score.text = "SCORE  %d" % SW.score
	if SW.is_command():
		if _sel != null and is_instance_valid(_sel) and _sel.has_method("order_label"):
			_hint.text = "DRONE %s · %s   ·   Flank / Hold / Attack   ·   MMB Fly   ·   scroll zoom" % [
				str(int(_sel.get("slot")) + 1),
				_sel.order_label()
			]
		else:
			_hint.text = "LMB click a drone   ·   then Flank / Hold / Attack   ·   MMB Fly   ·   scroll zoom"
		_pie.visible = _sel != null and is_instance_valid(_sel)
	else:
		if SW.escort_ready:
			_hint.text = "ESC launches a drone   ·   RMB thrust   ·   LMB fire   ·   MMB Command   ·   scroll zoom"
		else:
			_hint.text = "RMB thrust   ·   LMB fire   ·   MMB Command   ·   scroll zoom   ·   Esc cursor"
		_pie.visible = false
	_paint_gear()
	_mode.queue_redraw()
	get_child(0).queue_redraw()


func _paint_gear() -> void:
	_lit("SPD", SW.speed_ready or SW.speed_active, "SPD" + (" ON" if SW.speed_active else ""))
	var esc := "ESC"
	if SW.escort_level > 0:
		esc = "ESC %d" % SW.escort_level
	if SW.escort_ready:
		esc += " +"
	_lit("ESC", SW.escort_ready or SW.escort_level > 0, esc)
	_lit("GUN", SW.firepower_ready or SW.firepower_active, "GUN" + (" ON" if SW.firepower_active else ""))
	var grow := "GROW"
	if SW.growth_level > 0:
		grow = "GROW %d" % SW.growth_level
	_lit("GROW", SW.growth_ready, grow)


func _lit(key: String, on: bool, text: String) -> void:
	if not _gear.has(key):
		return
	var b: Button = _gear[key]
	b.text = text
	b.modulate = Color(1.0, 0.62, 0.16, 1.0 if on else 0.45)


func _process(_delta: float) -> void:
	_pip.queue_redraw()
	if _pie.visible:
		_pie.position_at(get_viewport().get_mouse_position())
	if SW.is_command() and _sel != null and is_instance_valid(_sel) and _sel.has_method("order_label"):
		_hint.text = "DRONE %s · %s   ·   Flank / Hold / Attack   ·   MMB Fly   ·   scroll zoom" % [
			str(int(_sel.get("slot")) + 1),
			_sel.order_label()
		]


func _draw_glass() -> void:
	var c: Control = get_child(0)
	var w := c.size.x
	var h := c.size.y
	if w < 8.0:
		return
	var a := Color(1.0, 0.62, 0.16, 0.82)
	var m := 46.0
	var ln := 78.0
	var t := 2.0
	# corner brackets
	c.draw_line(Vector2(m, m), Vector2(m + ln, m), a, t)
	c.draw_line(Vector2(m, m), Vector2(m, m + ln), a, t)
	c.draw_line(Vector2(w - m, m), Vector2(w - m - ln, m), a, t)
	c.draw_line(Vector2(w - m, m), Vector2(w - m, m + ln), a, t)
	c.draw_line(Vector2(m, h - m), Vector2(m + ln, h - m), a, t)
	c.draw_line(Vector2(m, h - m), Vector2(m, h - m - ln), a, t)
	c.draw_line(Vector2(w - m, h - m), Vector2(w - m - ln, h - m), a, t)
	c.draw_line(Vector2(w - m, h - m), Vector2(w - m, h - m - ln), a, t)
	# center reticle
	var cx := w * 0.5
	var cy := h * 0.5
	var r := 11.0
	c.draw_line(Vector2(cx - r, cy), Vector2(cx - 4, cy), a, 1.2)
	c.draw_line(Vector2(cx + 4, cy), Vector2(cx + r, cy), a, 1.2)
	c.draw_line(Vector2(cx, cy - r), Vector2(cx, cy - 4), a, 1.2)
	c.draw_line(Vector2(cx, cy + 4), Vector2(cx, cy + r), a, 1.2)
	c.draw_arc(Vector2(cx, cy), 22.0, 0.0, TAU, 32, Color(1.0, 0.62, 0.16, 0.28), 1.0)


func _draw_pip() -> void:
	if not SW.is_fly():
		return
	var mp := get_viewport().get_mouse_position()
	_pip.draw_circle(mp, 4.0, Color(1.0, 0.62, 0.16, 0.85))
	_pip.draw_arc(mp, 8.0, 0.0, TAU, 16, Color(1.0, 0.62, 0.16, 0.45), 1.0)
