extends StaticBody3D
class_name Asteroid

var _spin: Vector3 = Vector3.ZERO
var _mesh: Node3D


func configure(radius: float, seed_v: int) -> void:
	add_to_group("asteroids")
	collision_layer = 32
	collision_mask = 0
	_mesh = Node3D.new()
	add_child(_mesh)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_v
	_spin = Vector3(rng.randf_range(-0.12, 0.12), rng.randf_range(-0.18, 0.18), rng.randf_range(-0.08, 0.08))
	var lumps := rng.randi_range(2, 4)
	for i in lumps:
		var s := CSGSphere3D.new()
		s.radius = radius * rng.randf_range(0.45, 1.0)
		s.radial_segments = 8
		s.rings = 6
		s.material = Palette.rock
		s.position = Vector3(
			rng.randf_range(-0.45, 0.45) * radius,
			rng.randf_range(-0.4, 0.4) * radius,
			rng.randf_range(-0.45, 0.45) * radius
		)
		s.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		_mesh.add_child(s)
	if rng.randf() > 0.35:
		var chip := CSGBox3D.new()
		chip.size = Vector3.ONE * radius * rng.randf_range(0.5, 1.1)
		chip.rotation_degrees = Vector3(rng.randf() * 90.0, rng.randf() * 90.0, rng.randf() * 40.0)
		chip.material = Palette.hull_matte
		chip.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		_mesh.add_child(chip)
	var col := CollisionShape3D.new()
	var sph := SphereShape3D.new()
	sph.radius = radius * 0.85
	col.shape = sph
	add_child(col)


func _process(delta: float) -> void:
	if _mesh:
		_mesh.rotate_y(_spin.y * delta)
		_mesh.rotate_x(_spin.x * delta)
