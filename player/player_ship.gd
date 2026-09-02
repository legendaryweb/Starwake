extends CharacterBody3D
class_name PlayerShip

const GEAR_SPEED := [0.0, 26.0, 44.0, 72.0]
const ACCEL := 16.0
const COAST := 0.72
const SENS := 1.55

var _pitch: float = 0.0
var _yaw_visual: float = 0.0
var _alt_barrel: bool = false
var _hit_cd: float = 0.0

var _pivot: Node3D
var _visual: ShipVisual
var _camera: ShipCamera
var _cannon: Cannon
var _col: CollisionShape3D


func _ready() -> void:
	motion_mode = MOTION_MODE_FLOATING
	collision_layer = 1
	collision_mask = 2 | 16 | 32 # hostiles, pickups, asteroids
	_pivot = Node3D.new()
	_pivot.name = "PitchPivot"
	add_child(_pivot)
	_visual = ShipVisual.new()
	_visual.name = "Visual"
	_pivot.add_child(_visual)
	_camera = ShipCamera.new()
	_camera.name = "CameraRig"
	_pivot.add_child(_camera)
	_cannon = Cannon.new()
	_cannon.name = "Cannon"
	_pivot.add_child(_cannon)
	_col = CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(10.5, 2.0, 12.5)
	_col.shape = box
	_col.position = Vector3(0, 0, 0.4)
	add_child(_col)
	var magnet := Area3D.new()
	magnet.name = "Magnet"
	magnet.collision_layer = 0
	magnet.collision_mask = 16
	magnet.monitoring = true
	var mag_shape := CollisionShape3D.new()
	var sph := SphereShape3D.new()
	sph.radius = 5.2
	mag_shape.shape = sph
	magnet.add_child(mag_shape)
	add_child(magnet)
	magnet.area_entered.connect(_on_pickup)
	SW.growth_applied.connect(_on_growth)
	SW.gun_applied.connect(_on_gun)
	up_direction = Vector3.UP


func _on_growth(level: int) -> void:
	_visual.apply_growth(level)
	_camera.extra_back = 1.15 * float(level)
	var box := _col.shape as BoxShape3D
	if box:
		box.size = Vector3(10.5 + level * 0.4, 2.0, 12.5 + level * 1.28)
		_col.position.z = 0.4 + level * 0.55


func _on_gun(level: int) -> void:
	_visual.apply_guns(level)


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_mouse_capture"):
		SW.toggle_cursor()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("toggle_command"):
		SW.toggle_mode()
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_camera.add_scroll(-1.0)
			get_viewport().set_input_as_handled()
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_camera.add_scroll(1.0)
			get_viewport().set_input_as_handled()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if SW.can_shoot() and not _over_ui():
			_fire()


func _physics_process(delta: float) -> void:
	_hit_cd = maxf(0.0, _hit_cd - delta)
	if SW.can_look() and not _over_ui() and not SW.cursor_released:
		var vp := get_viewport().get_visible_rect().size
		var mp := get_viewport().get_mouse_position()
		var ndc := Vector2.ZERO
		if vp.y > 1.0:
			ndc = (mp / vp) * 2.0 - Vector2.ONE
		rotate_y(-ndc.x * SENS * delta)
		_pitch = clampf(_pitch - ndc.y * SENS * 0.85 * delta, -1.15, 1.15)
		_pivot.rotation.x = _pitch
		_yaw_visual = lerpf(_yaw_visual, ndc.x * 0.28, 1.0 - exp(-delta * 6.0))
		_visual.rotation.z = -_yaw_visual

	var thrusting := SW.can_thrust() and Input.is_action_pressed("thrust")
	SW.thrusting = thrusting
	_visual.set_thrust(1.0 if thrusting else 0.0, SW.speed_gear)
	_visual.set_zoom(_camera._shown)
	var look_dir := -_pivot.global_transform.basis.z
	var gear := clampi(SW.speed_gear, 1, 3)
	var max_spd: float = GEAR_SPEED[gear]
	max_spd *= 0.35 if SW.integrity < 12.0 else 1.0
	if thrusting:
		velocity = velocity.lerp(look_dir * max_spd, 1.0 - exp(-ACCEL * delta))
	else:
		velocity = velocity.lerp(Vector3.ZERO, 1.0 - exp(-COAST * delta))
	move_and_slide()
	SW.airspeed = velocity.length()
	_resolve_rocks()


func _resolve_rocks() -> void:
	for i in get_slide_collision_count():
		var c := get_slide_collision(i)
		var n := c.get_collider()
		if n != null and n.is_in_group("asteroids"):
			var nrm := c.get_normal()
			velocity = velocity.bounce(nrm) * 0.55 + nrm * 10.0
			if _hit_cd <= 0.0:
				SW.hit_rock(16.0)
				_hit_cd = 0.45


func _fire() -> void:
	var origin: Vector3
	var dir := -_pivot.global_transform.basis.z
	_alt_barrel = not _alt_barrel
	if _alt_barrel and _visual.gun_l:
		origin = _visual.gun_l.global_position
	elif _visual.gun_r:
		origin = _visual.gun_r.global_position
	else:
		origin = _pivot.global_position + dir * 6.0
	_cannon.fire(origin, dir, _visual.gun_scale())


func _over_ui() -> bool:
	var h := get_viewport().gui_get_hovered_control()
	if h == null:
		return false
	return h is BaseButton or h is LineEdit


func _on_pickup(area: Area3D) -> void:
	if area.has_method("collect"):
		area.collect()
