extends CanvasLayer
class_name Hud

var _mode: Label
var _score: Label
var _hint: Label
var _spd_read: Label
var _pip: Control
var _pie: PieMenu
var _btn_spd: Button
var _btn_gun: Button
var _btn_grow: Button

const DIM := Color(1.0, 0.62, 0.16, 0.32)
const LIT := Color(1.0, 0.78, 0.28, 0.92)
const HOT := Color(1.0, 0.92, 0.45, 1.0)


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

	_spd_read = _label(Vector2(28, 56), 22)
	_spd_read.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_spd_read.position = Vector2(28, 56)
	_spd_read.size = Vector2(520, 32)
	root.add_child(_spd_read)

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
	_refresh()


func _add_gear(root: Control) -> void:
	var bar := HBoxContainer.new()
	bar.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	bar.offset_left = -210
	bar.offset_right = 210
	bar.offset_top = -118
	bar.offset_bottom = -68
	bar.alignment = BoxContainer.ALIGNMENT_CENTER
	bar.add_theme_constant_override("separation", 12)
	root.add_child(bar)
	_btn_spd = _gear_btn("SPD")
	_btn_gun = _gear_btn("GUN")
	_btn_grow = _gear_btn("GROW")
	_btn_spd.pressed.connect(SW.activate_speed)
	_btn_gun.pressed.connect(SW.activate_firepower)
	_btn_grow.pressed.connect(SW.activate_growth)
	bar.add_child(_btn_spd)
	bar.add_child(_btn_gun)
	bar.add_child(_btn_grow)


func _gear_btn(text: String) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(120, 40)
	b.modulate = DIM
	b.mouse_filter = Control.MOUSE_FILTER_STOP
	b.focus_mode = Control.FOCUS_NONE
	return b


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
	_paint_gear()
	if SW.is_command():
		_hint.text = "LMB orders / gear   ·   MMB Fly   ·   scroll zoom   ·   Esc cursor"
		_pie.visible = true
	else:
		_hint.text = "RMB thrust   ·   LMB fire   ·   MMB Command   ·   scroll zoom   ·   Esc cursor"
		_pie.visible = false
	_mode.queue_redraw()
	get_child(0).queue_redraw()


func _paint_gear() -> void:
	var g := clampf(float(SW.speed_gear) / 3.0, 0.33, 1.0)
	_btn_spd.modulate = HOT if SW.speed_ready else Color(LIT.r, LIT.g, LIT.b, 0.45 + 0.55 * g)
	_btn_spd.text = "SPD  %d/3" % SW.speed_gear
	if SW.firepower_ready:
		_btn_gun.modulate = HOT
	elif SW.gun_level > 0:
		_btn_gun.modulate = LIT
	else:
		_btn_gun.modulate = DIM
	_btn_gun.text = "GUN  %d/%d" % [SW.gun_level, SW.MAX_GUN]
	_btn_grow.modulate = HOT if SW.growth_ready else (LIT if SW.growth_level > 0 else DIM)
	_btn_grow.text = "GROW  %d/%d" % [SW.growth_level, SW.MAX_GROWTH]


func _process(_delta: float) -> void:
	_pip.queue_redraw()
	if _spd_read:
		var tag := "THRUST" if SW.thrusting else "COAST"
		_spd_read.text = "SPD  %d/3   %d u/s   %s" % [SW.speed_gear, int(round(SW.airspeed)), tag]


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
	c.draw_line(Vector2(m, m), Vector2(m + ln, m), a, t)
	c.draw_line(Vector2(m, m), Vector2(m, m + ln), a, t)
	c.draw_line(Vector2(w - m, m), Vector2(w - m - ln, m), a, t)
	c.draw_line(Vector2(w - m, m), Vector2(w - m, m + ln), a, t)
	c.draw_line(Vector2(m, h - m), Vector2(m + ln, h - m), a, t)
	c.draw_line(Vector2(m, h - m), Vector2(m, h - m - ln), a, t)
	c.draw_line(Vector2(w - m, h - m), Vector2(w - m - ln, h - m), a, t)
	c.draw_line(Vector2(w - m, h - m), Vector2(w - m, h - m - ln), a, t)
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
