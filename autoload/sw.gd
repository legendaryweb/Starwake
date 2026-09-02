extends Node

signal score_changed(value: int)
signal mode_changed(is_fly: bool)
signal gear_changed
signal order_hold
signal order_flank
signal order_attack
signal escort_picked(node: Node)
signal escort_deselected
signal firepower_zone_changed(active: bool)
signal speed_boost_changed(active: bool)
signal growth_applied(level: int)
signal integrity_changed(value: float)

enum Mode { FLY, COMMAND }

var score: int = 0
var mode: int = Mode.FLY
var cursor_released: bool = false

var speed_ready: bool = false
var firepower_ready: bool = false
var growth_ready: bool = false
var speed_active: bool = false
var firepower_active: bool = false
var speed_time: float = 0.0
var firepower_time: float = 0.0
var growth_level: int = 0
var escort_ready: bool = false
var escort_level: int = 0
var _escort_charges: int = 0
var integrity: float = 100.0
var _regen_wait: float = 0.0

const SPEED_DUR := 7.0
const FP_DUR := 8.5
const MAX_GROWTH := 6
const MAX_ESCORTS := 4
const AMBER := Color(1.0, 0.62, 0.16)


func _ready() -> void:
	call_deferred("_apply_mouse")


func add_score(v: int) -> void:
	score += v
	score_changed.emit(score)


func toggle_mode() -> void:
	if cursor_released:
		return
	mode = Mode.COMMAND if mode == Mode.FLY else Mode.FLY
	mode_changed.emit(mode == Mode.FLY)
	_apply_mouse()


func toggle_cursor() -> void:
	cursor_released = not cursor_released
	_apply_mouse()


func is_fly() -> bool:
	return mode == Mode.FLY and not cursor_released


func is_command() -> bool:
	return mode == Mode.COMMAND and not cursor_released


func can_look() -> bool:
	return is_fly()


func can_thrust() -> bool:
	return is_fly() and integrity > 8.0


func can_shoot() -> bool:
	return is_fly()


func grant_speed() -> void:
	speed_ready = true
	gear_changed.emit()


func grant_firepower() -> void:
	firepower_ready = true
	gear_changed.emit()


func grant_growth() -> void:
	if growth_level >= MAX_GROWTH:
		add_score(40)
		return
	growth_ready = true
	gear_changed.emit()


func activate_speed() -> void:
	if cursor_released:
		return
	if not speed_ready or speed_active:
		return
	speed_ready = false
	speed_active = true
	speed_time = SPEED_DUR
	speed_boost_changed.emit(true)
	gear_changed.emit()


func activate_firepower() -> void:
	if cursor_released:
		return
	if not firepower_ready or firepower_active:
		return
	firepower_ready = false
	firepower_active = true
	firepower_time = FP_DUR
	firepower_zone_changed.emit(true)
	gear_changed.emit()


func activate_growth() -> void:
	if cursor_released:
		return
	if not growth_ready or growth_level >= MAX_GROWTH:
		return
	growth_ready = false
	growth_level += 1
	growth_applied.emit(growth_level)
	gear_changed.emit()


func grant_escort() -> void:
	# Required hook: pickups and HUD gear share this with speed/gun/grow.
	if escort_level + _escort_charges >= MAX_ESCORTS:
		add_score(25)
		return
	_escort_charges += 1
	escort_ready = true
	gear_changed.emit()


func activate_escort() -> void:
	if cursor_released:
		return
	if _escort_charges <= 0 or escort_level >= MAX_ESCORTS:
		return
	_escort_charges -= 1
	escort_ready = _escort_charges > 0
	escort_level += 1
	gear_changed.emit()


func hit_rock(amount: float) -> void:
	integrity = clampf(integrity - amount, 0.0, 100.0)
	_regen_wait = 1.8
	integrity_changed.emit(integrity)


func _process(delta: float) -> void:
	if speed_active:
		speed_time -= delta
		if speed_time <= 0.0:
			speed_active = false
			speed_boost_changed.emit(false)
			gear_changed.emit()
	if firepower_active:
		firepower_time -= delta
		if firepower_time <= 0.0:
			firepower_active = false
			firepower_zone_changed.emit(false)
			gear_changed.emit()
	if _regen_wait > 0.0:
		_regen_wait -= delta
	elif integrity < 100.0:
		integrity = minf(100.0, integrity + 8.0 * delta)
		integrity_changed.emit(integrity)


func _apply_mouse() -> void:
	if cursor_released:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif mode == Mode.COMMAND:
		Input.mouse_mode = Input.MOUSE_MODE_CONFINED
	else:
		Input.mouse_mode = Input.MOUSE_MODE_CONFINED_HIDDEN
