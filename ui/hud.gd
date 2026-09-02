extends CanvasLayer
class_name Hud

var _mode: Label
var _score: Label
var _hint: Label
var _pip: Control
var _pie: PieMenu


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

	_add_stub_gear(root)
	_pie = PieMenu.new()
	root.add_child(_pie)

	_pip = Control.new()
	_pip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pip.set_anchors_preset(Control.PRESET_FULL_RECT)
	_pip.draw.connect(_draw_pip)
	root.add_child(_pip)

	SW.score_changed.connect(_refresh)
	SW.mode_changed.connect(func(_f): _refresh())
	_refresh()


func _add_stub_gear(root: Control) -> void:
	var bar := HBoxContainer.new()
	bar.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	bar.position = Vector2(0, 0)
	bar.offset_left = -210
	bar.offset_right = 210
	bar.offset_top = -92
	bar.offset_bottom = -48
	bar.alignment = BoxContainer.ALIGNMENT_CENTER
	bar.add_theme_constant_override("separation", 12)
	root.add_child(bar)
	for t in ["SPD", "GUN", "GROW"]:
		var b := Button.new()
		b.text = t
		b.custom_minimum_size = Vector2(120, 40)
		b.modulate = Color(1.0, 0.62, 0.16, 0.45)
		b.mouse_filter = Control.MOUSE_FILTER_STOP
		b.pressed.connect(func(): pass)
		bar.add_child(b)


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
		_hint.text = "LMB pick / UI   ·   gear stubs   ·   MMB Fly   ·   scroll zoom   ·   Esc cursor"
		_pie.visible = true
	else:
		_hint.text = "RMB thrust   ·   LMB fire   ·   MMB Command   ·   scroll zoom   ·   Esc cursor"
		_pie.visible = false
	_mode.queue_redraw()
	get_child(0).queue_redraw()


func _process(_delta: float) -> void:
	_pip.queue_redraw()
	if _pie.visible:
		_pie.position_at(get_viewport().get_mouse_position())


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
