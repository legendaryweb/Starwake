extends CharacterBody3D
class_name Escort

## Homeworld-style wingman. Orders come from the cockpit pie, not an RTS map.

enum Order { FLANK, HOLD, ATTACK }

const CATCH_SPEED := 78.0
const FIRE_RANGE := 48.0
const ATTACK_RANGE := 70.0
const SCAN_EVERY := 0.22

var order: int = Order.FLANK
var slot: int = 0
var selected: bool = false
var hold_pos: Vector3 = Vector3.ZERO

var _player: Node3D
var _visual: EscortVisual
var _target: Node3D
var _scan_cd: float = 0.0
var _gun_cd: float = 0.0
var _gun_side: bool = false
var _query_shape: SphereShape3D


func bind(player: Node3D, wing_slot: int) -> void:
	_player = player
	slot = wing_slot


func _ready() -> void:
	motion_mode = MOTION_MODE_FLOATING
	collision_layer = 4
	collision_mask = 32
	add_to_group("escorts")
	_visual = EscortVisual.new()
	_visual.name = "Visual"
	add_child(_visual)
	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(2.6, 1.1, 3.2)
	col.shape = box
	add_child(col)
	_query_shape = SphereShape3D.new()
	_query_shape.radius = ATTACK_RANGE
	up_direction = Vector3.UP


func flank_offset() -> Vector3:
	var offsets: Array[Vector3] = [
		Vector3(-6.4, 1.35, -9.2),
		Vector3(6.4, 1.35, -9.2),
		Vector3(-9.2, 3.1, -6.4),
		Vector3(9.2, 3.1, -6.4),
	]
	return offsets[slot % offsets.size()]


func flank_world() -> Vector3:
	if _player == null or not is_instance_valid(_player):
		return global_position
	var pivot := _player.get_node_or_null("PitchPivot") as Node3D
	if pivot:
		return pivot.to_global(flank_offset())
	return _player.to_global(flank_offset())


func order_label() -> String:
	match order:
		Order.HOLD:
			return "HOLD"
		Order.ATTACK:
			return "ATTACK"
		_:
			return "FLANK"


func command_flank() -> void:
	order = Order.FLANK
	_ack()


func command_hold() -> void:
	order = Order.HOLD
	hold_pos = global_position
	_ack()


func command_attack() -> void:
	order = Order.ATTACK
	_target = null
	_ack()


func set_selected(on: bool) -> void:
	selected = on
	if _visual:
		_visual.set_selected(on)


func _ack() -> void:
	if _visual:
		_visual.pulse_ack()


func _physics_process(delta: float) -> void:
	if _player == null or not is_instance_valid(_player):
		return
	_scan_cd = maxf(0.0, _scan_cd - delta)
	_gun_cd = maxf(0.0, _gun_cd - delta)
	var face := _player_forward()
	var thrusting := false
	match order:
		Order.HOLD:
			_steer_to(hold_pos, face, delta, false)
			thrusting = velocity.length() > 2.0
		Order.ATTACK:
			var tgt := _acquire()
			if tgt:
				var aim := (tgt.global_position - global_position)
				if aim.length_squared() > 0.01:
					aim = aim.normalized()
					var standoff := tgt.global_position - aim * 7.5
					_steer_to(standoff, aim, delta, false)
					_try_fire(aim)
					thrusting = true
			else:
				_steer_to(flank_world(), face, delta, true)
				thrusting = _away_from_slot()
		_:
			_steer_to(flank_world(), face, delta, true)
			thrusting = _away_from_slot()
	if _visual:
		_visual.set_thrust(1.0 if thrusting else 0.25)


func _away_from_slot() -> bool:
	return global_position.distance_to(flank_world()) > 2.4


func _player_forward() -> Vector3:
	if _player == null:
		return -global_transform.basis.z
	var pivot := _player.get_node_or_null("PitchPivot") as Node3D
	if pivot:
		return -pivot.global_transform.basis.z
	return -_player.global_transform.basis.z


func _steer_to(target: Vector3, face: Vector3, delta: float, match_player: bool) -> void:
	var to := target - global_position
	var dist := to.length()
	var desired := Vector3.ZERO
	if dist > 0.08:
		desired = to * (8.5 if not match_player else 5.6)
	if match_player and _player is CharacterBody3D:
		desired += (_player as CharacterBody3D).velocity
	if desired.length() > CATCH_SPEED:
		desired = desired.normalized() * CATCH_SPEED
	var blend := 14.0 if not match_player else 10.0
	velocity = velocity.lerp(desired, 1.0 - exp(-blend * delta))
	move_and_slide()
	if face.length_squared() > 0.0008:
		_face(face, delta)


func _face(dir: Vector3, delta: float) -> void:
	dir = dir.normalized()
	var up := Vector3.UP
	if absf(dir.dot(up)) > 0.96:
		up = Vector3.RIGHT
	var look := Basis.looking_at(dir, up)
	global_basis = global_basis.slerp(look, 1.0 - exp(-8.0 * delta)).orthonormalized()


func _acquire() -> Node3D:
	if is_instance_valid(_target):
		if global_position.distance_to(_target.global_position) < ATTACK_RANGE * 1.3:
			return _target
	_target = null
	if _scan_cd > 0.0:
		return null
	_scan_cd = SCAN_EVERY
	_target = _nearest_hostile()
	return _target


func _nearest_hostile() -> Node3D:
	var space := get_world_3d().direct_space_state
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = _query_shape
	q.transform = Transform3D(Basis.IDENTITY, global_position)
	q.collision_mask = 2
	q.collide_with_areas = true
	q.collide_with_bodies = true
	q.exclude = [get_rid()]
	var hits := space.intersect_shape(q, 12)
	var best: Node3D = null
	var best_d := ATTACK_RANGE
	for h in hits:
		var n: Node = h.get("collider")
		if n == null or n == self or n == _player:
			continue
		if n is Node3D and n.has_method("hurt"):
			var d := global_position.distance_to((n as Node3D).global_position)
			if d < best_d:
				best_d = d
				best = n
	return best


func _try_fire(aim: Vector3) -> void:
	if _gun_cd > 0.0 or _visual == null or _visual.gun_muzzle == null:
		return
	if not is_instance_valid(_target):
		return
	if global_position.distance_to(_target.global_position) > FIRE_RANGE:
		return
	var look := -global_transform.basis.z
	if look.dot(aim) < 0.72:
		return
	var muzzle := _visual.gun_muzzle.global_position
	_gun_side = not _gun_side
	muzzle += global_transform.basis.x * (0.18 if _gun_side else -0.18)
	# Existing Bolt, added to the tree before setup() so look_at is legal.
	# (Cannon.fire() calls setup first; that is player-cannon code — leave it.)
	var host := get_tree().current_scene
	if host == null:
		host = get_tree().root
	var bolt := Bolt.new()
	host.add_child(bolt)
	var fat := 1.35 if _wing_count() >= 2 else 1.0
	bolt.setup(muzzle, aim, fat, SW.firepower_active)
	_gun_cd = 0.07 if SW.firepower_active else 0.22


func _wing_count() -> int:
	var w := get_parent() as Wing
	if w:
		return w.drones().size()
	return 1
