extends Area3D
class_name Bolt

var _dir: Vector3 = Vector3.FORWARD
var _speed: float = 220.0
var _life: float = 2.1
var _dmg: int = 1


func setup(origin: Vector3, dir: Vector3, grow_scale: float, gun_level: int) -> void:
	_dir = dir.normalized()
	global_position = origin
	if _dir.length_squared() > 0.0001:
		var up := Vector3.UP
		if absf(_dir.dot(up)) > 0.98:
			up = Vector3.RIGHT
		look_at_from_position(origin, origin + _dir, up)
	_speed = 210.0 + 42.0 * float(gun_level)
	_dmg = 1 + gun_level
	collision_layer = 8
	collision_mask = 2
	monitorable = true
	monitoring = true
	var body := CSGBox3D.new()
	var gs := clampf(grow_scale, 1.0, 2.6)
	var fat := 1.0 + 0.55 * float(gun_level)
	body.size = Vector3(0.1 * gs * fat, 0.1 * gs * fat, 1.35 * gs * (1.0 + 0.18 * float(gun_level)))
	body.material = Palette.bolt
	body.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	add_child(body)
	var sh := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = body.size
	sh.shape = box
	add_child(sh)
	var light := OmniLight3D.new()
	light.light_color = Palette.AMBER
	light.light_energy = 1.4 * gs * (1.0 + 0.25 * float(gun_level))
	light.omni_range = 4.5 * gs
	light.shadow_enabled = false
	add_child(light)
	area_entered.connect(_on_area)
	body_entered.connect(_on_body)


func _physics_process(delta: float) -> void:
	global_position += _dir * _speed * delta
	_life -= delta
	if _life <= 0.0:
		queue_free()


func _on_area(a: Area3D) -> void:
	if a.has_method("hurt"):
		a.hurt(_dmg)
		queue_free()


func _on_body(b: Node) -> void:
	if b.has_method("hurt"):
		b.hurt(_dmg)
		queue_free()
