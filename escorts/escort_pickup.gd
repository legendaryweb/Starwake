extends Area3D
class_name EscortPickup

## Collectible drone pod. Magnet on the player already calls collect().


func _ready() -> void:
	collision_layer = 16
	collision_mask = 0
	monitoring = false
	monitorable = true
	_build()


func _build() -> void:
	var hull: Material = Palette.hull
	var amber: Material = Palette.amber_unlit
	var emit: Material = Palette.amber_emit
	var body := CSGBox3D.new()
	body.size = Vector3(0.7, 0.28, 1.15)
	body.material = hull
	body.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	add_child(body)
	var wing := CSGBox3D.new()
	wing.size = Vector3(1.35, 0.06, 0.38)
	wing.material = hull
	wing.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	add_child(wing)
	var nose := CSGBox3D.new()
	nose.size = Vector3(0.22, 0.14, 0.35)
	nose.position = Vector3(0.0, 0.0, -0.7)
	nose.material = hull
	nose.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	add_child(nose)
	var lamp := CSGBox3D.new()
	lamp.size = Vector3(0.12, 0.08, 0.12)
	lamp.position = Vector3(0.0, 0.18, 0.0)
	lamp.material = emit
	lamp.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	add_child(lamp)
	var stripe := CSGBox3D.new()
	stripe.size = Vector3(0.5, 0.04, 0.06)
	stripe.position = Vector3(0.0, 0.02, 0.48)
	stripe.material = amber
	stripe.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	add_child(stripe)
	var sh := CollisionShape3D.new()
	var sph := SphereShape3D.new()
	sph.radius = 1.15
	sh.shape = sph
	add_child(sh)
	var o := OmniLight3D.new()
	o.light_color = Palette.AMBER
	o.light_energy = 1.8
	o.omni_range = 7.0
	o.shadow_enabled = false
	add_child(o)


func _process(delta: float) -> void:
	rotate_y(1.5 * delta)
	position.y += sin(Time.get_ticks_msec() * 0.004 + float(get_instance_id() % 12)) * 0.4 * delta


func collect() -> void:
	var wings := get_tree().get_nodes_in_group("escort_wing")
	var launched := false
	if not wings.is_empty() and wings[0] is Wing:
		launched = (wings[0] as Wing).launch_one()
	if not launched:
		SW.add_score(25)
	queue_free()
