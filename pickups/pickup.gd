extends Area3D
class_name Pickup

enum Kind { FIREPOWER, GROW, SPEED }

var kind: Kind = Kind.FIREPOWER
var potency: int = 1


func configure(k: Kind, size_mult: float, p: int) -> void:
	kind = k
	potency = p
	collision_layer = 16
	collision_mask = 0
	monitoring = false
	monitorable = true
	var mat: Material = Palette.pickup if k != Kind.GROW else Palette.grow_mat
	if k == Kind.GROW:
		var box := CSGBox3D.new()
		box.size = Vector3(0.55, 0.35, 1.1 + 0.4 * size_mult) * size_mult
		box.material = mat
		box.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		add_child(box)
	else:
		var cyl := CSGCylinder3D.new()
		cyl.radius = 0.28 * size_mult
		cyl.height = 0.7 * size_mult
		cyl.sides = 6
		cyl.material = mat
		cyl.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		add_child(cyl)
	var sh := CollisionShape3D.new()
	var sph := SphereShape3D.new()
	sph.radius = 1.1 * size_mult
	sh.shape = sph
	add_child(sh)
	var o := OmniLight3D.new()
	o.light_color = Palette.AMBER
	o.light_energy = 1.1 * size_mult
	o.omni_range = 4.5 * size_mult
	o.shadow_enabled = false
	add_child(o)


func _process(delta: float) -> void:
	rotate_y(1.4 * delta)
	position.y += sin(Time.get_ticks_msec() * 0.004 + float(get_instance_id() % 12)) * 0.4 * delta


func collect() -> void:
	match kind:
		Kind.GROW:
			SW.grant_growth()
		Kind.SPEED:
			SW.grant_speed()
		_:
			SW.grant_firepower()
	queue_free()
