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
signal gun_applied(level: int)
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
var speed_gear: int = 1
var gun_level: int = 0
var growth_level: int = 0
var airspeed: float = 0.0
var thrusting: bool = false
var integrity: float = 100.0
var _regen_wait: float = 0.0

const SPEED_GEARS := 3
const MAX_GUN := 4
const MAX_GROWTH := 6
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
	if speed_gear < SPEED_GEARS:
		speed_gear += 1
	else:
		add_score(25)
	_sync_speed_flags()
	gear_changed.emit()


func grant_firepower() -> void:
	if gun_level >= MAX_GUN:
		add_score(30)
		return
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
	speed_gear = speed_gear % SPEED_GEARS + 1
	if speed_ready:
		speed_ready = false
	_sync_speed_flags()
	gear_changed.emit()


func activate_firepower() -> void:
	if cursor_released:
		return
	if not firepower_ready or gun_level >= MAX_GUN:
		return
	firepower_ready = false
	gun_level += 1
	firepower_active = gun_level > 0
	gun_applied.emit(gun_level)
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


func hit_rock(amount: float) -> void:
	integrity = clampf(integrity - amount, 0.0, 100.0)
	_regen_wait = 1.8
	integrity_changed.emit(integrity)


func _sync_speed_flags() -> void:
	speed_active = speed_gear >= 3
	speed_boost_changed.emit(speed_gear > 1)


func _process(delta: float) -> void:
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
