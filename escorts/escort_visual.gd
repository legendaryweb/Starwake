extends Node3D
class_name EscortVisual

## Small charcoal delta fighter — same family as the player ship, not a cube.

var gun_muzzle: Marker3D
var _thrust: float = 0.0
var _nozzle_lights: Array[OmniLight3D] = []
var _nozzle_glows: Array[Sprite3D] = []
var _select_ring: Node3D
var _ack: float = 0.0


func _ready() -> void:
	_build()


func set_thrust(amount: float) -> void:
	_thrust = clampf(amount, 0.0, 1.0)


func set_selected(on: bool) -> void:
	if _select_ring:
		_select_ring.visible = on


func pulse_ack() -> void:
	_ack = 1.0


func _process(delta: float) -> void:
	_ack = maxf(0.0, _ack - delta * 2.8)
	var pulse := 1.4 + _thrust * 4.2 + sin(Time.get_ticks_msec() * 0.014) * 0.18 + _ack * 3.0
	for o in _nozzle_lights:
		o.light_energy = pulse
	var sc := 0.7 + _thrust * 0.45 + _ack * 0.35
	for g in _nozzle_glows:
		g.pixel_size = 0.022 * sc
		g.modulate.a = 0.55 + _thrust * 0.4 + _ack * 0.3


func _build() -> void:
	var hull: Material = Palette.hull
	var matte: Material = Palette.hull_matte
	var amber: Material = Palette.amber_unlit
	var emit: Material = Palette.amber_emit

	# Faceted nose
	_box(self, Vector3(0.10, 0.06, 0.28), Vector3(0.0, 0.02, -1.42), hull)
	_box(self, Vector3(0.22, 0.10, 0.34), Vector3(0.0, 0.0, -1.18), hull)
	_box(self, Vector3(0.38, 0.14, 0.40), Vector3(0.0, -0.02, -0.88), hull)
	_box(self, Vector3(0.08, 0.04, 0.42), Vector3(-0.16, 0.06, -0.95), amber)
	_box(self, Vector3(0.08, 0.04, 0.42), Vector3(0.16, 0.06, -0.95), amber)

	# Core + canopy brow
	_box(self, Vector3(0.52, 0.22, 1.35), Vector3(0.0, -0.04, -0.05), hull)
	_box(self, Vector3(0.34, 0.14, 0.85), Vector3(0.0, 0.12, 0.05), hull)
	_box(self, Vector3(0.48, 0.02, 1.1), Vector3(0.0, 0.08, -0.05), Palette.groove)

	var glass := CSGSphere3D.new()
	glass.radius = 0.28
	glass.radial_segments = 12
	glass.rings = 8
	glass.material = Palette.glass
	glass.position = Vector3(0.0, 0.16, -0.35)
	glass.scale = Vector3(0.72, 0.42, 1.05)
	glass.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	add_child(glass)

	# Swept stub wings
	_box(self, Vector3(1.55, 0.05, 0.42), Vector3(0.0, -0.04, 0.15), hull, Vector3(0, 18, 0))
	_box(self, Vector3(1.55, 0.05, 0.42), Vector3(0.0, -0.04, 0.15), hull, Vector3(0, -18, 0))
	_box(self, Vector3(0.55, 0.04, 0.08), Vector3(-1.15, -0.02, 0.42), amber)
	_box(self, Vector3(0.55, 0.04, 0.08), Vector3(1.15, -0.02, 0.42), amber)
	_box(self, Vector3(0.22, 0.12, 0.35), Vector3(-1.35, -0.02, 0.55), matte)
	_box(self, Vector3(0.22, 0.12, 0.35), Vector3(1.35, -0.02, 0.55), matte)

	# Twin engines + canted tails
	_box(self, Vector3(0.42, 0.18, 0.55), Vector3(0.0, -0.02, 0.78), hull)
	_box(self, Vector3(0.05, 0.38, 0.28), Vector3(-0.14, 0.22, 0.82), hull, Vector3(0, 0, -24))
	_box(self, Vector3(0.05, 0.38, 0.28), Vector3(0.14, 0.22, 0.82), hull, Vector3(0, 0, 24))
	_cyl(self, 0.10, 0.38, Vector3(-0.16, -0.02, 0.95), hull, Vector3(90, 0, 0), 10)
	_cyl(self, 0.10, 0.38, Vector3(0.16, -0.02, 0.95), hull, Vector3(90, 0, 0), 10)
	_cyl(self, 0.07, 0.12, Vector3(-0.16, -0.02, 1.12), Palette.engine_core, Vector3(90, 0, 0), 10)
	_cyl(self, 0.07, 0.12, Vector3(0.16, -0.02, 1.12), Palette.engine_core, Vector3(90, 0, 0), 10)

	_nozzle_lights.append(_omni(Vector3(-0.16, -0.02, 1.18), 1.6, 3.2))
	_nozzle_lights.append(_omni(Vector3(0.16, -0.02, 1.18), 1.6, 3.2))
	_nozzle_glows.append(_glow(Vector3(-0.16, -0.02, 1.22)))
	_nozzle_glows.append(_glow(Vector3(0.16, -0.02, 1.22)))

	# Twin guns on the cowl
	_box(self, Vector3(0.05, 0.04, 0.32), Vector3(-0.18, -0.08, -1.12), matte)
	_box(self, Vector3(0.05, 0.04, 0.32), Vector3(0.18, -0.08, -1.12), matte)
	_box(self, Vector3(0.04, 0.03, 0.06), Vector3(-0.18, -0.08, -1.28), emit)
	_box(self, Vector3(0.04, 0.03, 0.06), Vector3(0.18, -0.08, -1.28), emit)
	gun_muzzle = Marker3D.new()
	gun_muzzle.position = Vector3(0.0, -0.08, -1.36)
	add_child(gun_muzzle)

	_select_ring = Node3D.new()
	_select_ring.name = "SelectRing"
	_select_ring.visible = false
	add_child(_select_ring)
	var ring := CSGTorus3D.new()
	ring.inner_radius = 1.15
	ring.outer_radius = 1.28
	ring.sides = 18
	ring.ring_sides = 6
	ring.material = amber
	ring.rotation_degrees = Vector3(90, 0, 0)
	ring.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	_select_ring.add_child(ring)
	var pip := OmniLight3D.new()
	pip.light_color = Palette.AMBER
	pip.light_energy = 1.1
	pip.omni_range = 4.0
	pip.shadow_enabled = false
	_select_ring.add_child(pip)


func _box(parent: Node, size: Vector3, pos: Vector3, mat: Material, rot_deg: Vector3 = Vector3.ZERO) -> void:
	var b := CSGBox3D.new()
	b.size = size
	b.position = pos
	b.rotation_degrees = rot_deg
	b.material = mat
	b.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	parent.add_child(b)


func _cyl(parent: Node, radius: float, height: float, pos: Vector3, mat: Material, rot_deg: Vector3, sides: int) -> void:
	var c := CSGCylinder3D.new()
	c.radius = radius
	c.height = height
	c.sides = sides
	c.position = pos
	c.rotation_degrees = rot_deg
	c.material = mat
	c.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	parent.add_child(c)


func _omni(pos: Vector3, energy: float, rng: float) -> OmniLight3D:
	var o := OmniLight3D.new()
	o.light_color = Color(1.0, 0.5, 0.12)
	o.light_energy = energy
	o.omni_range = rng
	o.omni_attenuation = 1.85
	o.position = pos
	o.shadow_enabled = false
	add_child(o)
	return o


func _glow(pos: Vector3) -> Sprite3D:
	var s := Sprite3D.new()
	s.texture = Palette.glow_tex
	s.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	s.pixel_size = 0.022
	s.modulate = Color(1.0, 0.55, 0.16, 0.8)
	s.position = pos
	s.shaded = false
	s.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	add_child(s)
	return s
