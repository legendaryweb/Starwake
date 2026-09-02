extends Area3D
class_name SpaceJunk

var hp: int = 1
var _drift: Vector3 = Vector3.ZERO


func configure(kind: int, seed_v: int) -> void:
	collision_layer = 2
	collision_mask = 0
	monitorable = true
	monitoring = false
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_v
	_drift = Vector3(rng.randf_range(-2, 2), rng.randf_range(-1.5, 1.5), rng.randf_range(-1, 4))
	hp = 1 if kind == 0 else 2
	if kind == 0:
		var s := CSGSphere3D.new()
		s.radius = rng.randf_range(0.7, 1.4)
		s.radial_segments = 6
		s.rings = 4
		s.material = Palette.rock
		s.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		add_child(s)
	else:
		var b := CSGBox3D.new()
		b.size = Vector3(1.6, 0.35, 1.6)
		b.material = Palette.drone
		b.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		add_child(b)
		var eye := CSGSphere3D.new()
		eye.radius = 0.18
		eye.material = Palette.drone_eye
		eye.position = Vector3(0, 0, -0.7)
		eye.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		add_child(eye)
	var sh := CollisionShape3D.new()
	var sph := SphereShape3D.new()
	sph.radius = 1.5
	sh.shape = sph
	add_child(sh)


func _process(delta: float) -> void:
	rotate_y(0.7 * delta)
	global_position += _drift * delta


func hurt(amount: int) -> void:
	hp -= amount
	if hp <= 0:
		SW.add_score(10)
		queue_free()
