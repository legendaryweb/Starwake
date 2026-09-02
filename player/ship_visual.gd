extends Node3D
class_name ShipVisual

## Charcoal delta fighter. Grows nose-to-tail. Dual engines, canted tails, intakes.

var growth: int = 0
var _thrust: float = 0.0
var _stern: Node3D
var _interior: Node3D
var _grow_root: Node3D
var _gun_root: Node3D
var _nozzle_lights: Array[OmniLight3D] = []
var _nozzle_glows: Array[Sprite3D] = []
var _trails: Array[GPUParticles3D] = []
var _segs: Array[Node3D] = []
var gun_l: Marker3D
var gun_r: Marker3D

const SEG_LEN := 1.28
const MAX_SEGS := 6


func _ready() -> void:
	_build()
	apply_growth(0)


func set_thrust(amount: float) -> void:
	_thrust = clampf(amount, 0.0, 1.0)


func set_zoom(zoom_t: float) -> void:
	if _interior:
		_interior.visible = zoom_t < 0.14


func apply_growth(level: int) -> void:
	growth = clampi(level, 0, MAX_SEGS)
	for i in _segs.size():
		_segs[i].visible = i < growth
	if _stern:
		_stern.position.z = SEG_LEN * float(growth)
	if _gun_root:
		var s := 1.0 + 0.18 * float(growth)
		_gun_root.scale = Vector3(s, s, 1.0 + 0.22 * float(growth))


func gun_scale() -> float:
	return 1.0 + 0.2 * float(growth)


func _process(_delta: float) -> void:
	var pulse := 2.2 + _thrust * 6.5 + sin(Time.get_ticks_msec() * 0.011) * 0.25
	for o in _nozzle_lights:
		o.light_energy = pulse
	var sc := 1.0 + _thrust * 0.4
	for g in _nozzle_glows:
		g.pixel_size = 0.042 * sc
		g.modulate.a = 0.65 + _thrust * 0.35
	for t in _trails:
		t.amount_ratio = 0.35 + _thrust * 0.65
		var pm := t.process_material as ParticleProcessMaterial
		if pm:
			pm.initial_velocity_min = 8.0 + _thrust * 18.0
			pm.initial_velocity_max = 14.0 + _thrust * 32.0


func _build() -> void:
	var hull: Material = Palette.hull
	var matte: Material = Palette.hull_matte
	var pit: Material = Palette.cockpit
	var groove: Material = Palette.groove
	var amber: Material = Palette.amber_unlit
	var emit: Material = Palette.amber_emit

	# --- Nose: faceted pyramid ---
	_box(self, Vector3(0.22, 0.12, 0.55), Vector3(0.0, 0.02, -6.35), hull)
	_box(self, Vector3(0.55, 0.22, 0.85), Vector3(0.0, 0.0, -5.75), hull)
	_box(self, Vector3(1.05, 0.34, 1.05), Vector3(0.0, -0.04, -5.05), hull)
	_box(self, Vector3(1.7, 0.46, 1.25), Vector3(0.0, -0.08, -4.25), hull)
	_box(self, Vector3(2.35, 0.52, 1.4), Vector3(0.0, -0.1, -3.35), hull) # cowl
	_box(self, Vector3(1.35, 0.28, 1.1), Vector3(0.0, 0.22, -3.15), hull) # brow
	_box(self, Vector3(0.08, 0.06, 1.6), Vector3(-0.55, 0.12, -4.6), amber) # running
	_box(self, Vector3(0.08, 0.06, 1.6), Vector3(0.55, 0.12, -4.6), amber)

	# Fuselage core
	_box(self, Vector3(2.15, 0.78, 5.4), Vector3(0.0, -0.16, -0.35), hull)
	_box(self, Vector3(1.45, 0.52, 3.6), Vector3(0.0, 0.32, 0.55), hull)
	_box(self, Vector3(2.0, 0.04, 4.8), Vector3(0.0, 0.24, -0.2), groove) # panel line
	_box(self, Vector3(0.04, 0.5, 4.2), Vector3(-0.9, 0.0, -0.3), groove)
	_box(self, Vector3(0.04, 0.5, 4.2), Vector3(0.9, 0.0, -0.3), groove)

	# Rectangular intakes
	_box(self, Vector3(0.62, 0.42, 1.55), Vector3(-1.28, 0.02, -0.85), hull)
	_box(self, Vector3(0.62, 0.42, 1.55), Vector3(1.28, 0.02, -0.85), hull)
	_box(self, Vector3(0.42, 0.28, 1.2), Vector3(-1.28, 0.02, -0.95), matte)
	_box(self, Vector3(0.42, 0.28, 1.2), Vector3(1.28, 0.02, -0.95), matte)
	_box(self, Vector3(0.12, 0.08, 0.18), Vector3(-1.28, 0.18, -0.15), emit)
	_box(self, Vector3(0.12, 0.08, 0.18), Vector3(1.28, 0.18, -0.15), emit)

	_delta_wing(-1.0, hull, amber)
	_delta_wing(1.0, hull, amber)

	# Growth inserts (hidden until grown) — lengthen mid-body
	_grow_root = Node3D.new()
	_grow_root.name = "GrowSpine"
	_grow_root.position = Vector3(0.0, -0.12, 2.15)
	add_child(_grow_root)
	for i in MAX_SEGS:
		var seg := Node3D.new()
		seg.position.z = SEG_LEN * (0.5 + float(i))
		_box(seg, Vector3(2.05, 0.72, SEG_LEN * 0.92), Vector3.ZERO, hull)
		_box(seg, Vector3(1.35, 0.48, SEG_LEN * 0.8), Vector3(0.0, 0.46, 0.0), hull)
		_box(seg, Vector3(0.7, 0.05, 0.08), Vector3(0.0, 0.22, 0.0), emit)
		seg.visible = false
		_grow_root.add_child(seg)
		_segs.append(seg)

	# Stern: engines + canted tails (slides back with growth)
	_stern = Node3D.new()
	_stern.name = "Stern"
	_stern.position.z = 0.0
	add_child(_stern)
	var stern_base_z := 3.35
	_box(_stern, Vector3(1.7, 0.7, 2.2), Vector3(0.0, -0.1, stern_base_z), hull)
	_box(_stern, Vector3(0.14, 1.45, 1.05), Vector3(-0.58, 0.72, stern_base_z + 0.55), hull, Vector3(0, 0, -28))
	_box(_stern, Vector3(0.14, 1.45, 1.05), Vector3(0.58, 0.72, stern_base_z + 0.55), hull, Vector3(0, 0, 28))
	_box(_stern, Vector3(0.06, 0.55, 0.08), Vector3(-0.72, 1.15, stern_base_z + 0.4), amber, Vector3(0, 0, -28))
	_box(_stern, Vector3(0.06, 0.55, 0.08), Vector3(0.72, 1.15, stern_base_z + 0.4), amber, Vector3(0, 0, 28))

	var nz := stern_base_z + 1.15
	var nozzles := [
		Vector3(-1.15, 0.28, nz), Vector3(1.15, 0.28, nz),
		Vector3(-1.15, -0.42, nz), Vector3(1.15, -0.42, nz)
	]
	for pos in nozzles:
		_nozzle(_stern, pos, hull, matte)

	# Guns on the cowl — scale with growth
	_gun_root = Node3D.new()
	_gun_root.name = "Guns"
	add_child(_gun_root)
	_box(_gun_root, Vector3(0.16, 0.12, 1.15), Vector3(-0.72, -0.18, -4.85), matte)
	_box(_gun_root, Vector3(0.16, 0.12, 1.15), Vector3(0.72, -0.18, -4.85), matte)
	_box(_gun_root, Vector3(0.1, 0.08, 0.18), Vector3(-0.72, -0.18, -5.45), emit)
	_box(_gun_root, Vector3(0.1, 0.08, 0.18), Vector3(0.72, -0.18, -5.45), emit)
	gun_l = Marker3D.new()
	gun_l.position = Vector3(-0.72, -0.18, -5.55)
	_gun_root.add_child(gun_l)
	gun_r = Marker3D.new()
	gun_r.position = Vector3(0.72, -0.18, -5.55)
	_gun_root.add_child(gun_r)

	# Canopy glass
	var glass := CSGSphere3D.new()
	glass.radius = 1.02
	glass.radial_segments = 16
	glass.rings = 10
	glass.material = Palette.glass
	glass.position = Vector3(0.0, 0.58, -1.45)
	glass.scale = Vector3(0.82, 0.5, 1.28)
	glass.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	add_child(glass)

	# Thick canopy struts
	_box(self, Vector3(0.28, 1.18, 0.38), Vector3(-0.9, 0.6, -1.95), pit, Vector3(10, 14, 12))
	_box(self, Vector3(0.28, 1.18, 0.38), Vector3(0.9, 0.6, -1.95), pit, Vector3(10, -14, -12))
	_box(self, Vector3(0.2, 1.0, 0.24), Vector3(-0.86, 0.55, -0.15), pit, Vector3(0, 0, 10))
	_box(self, Vector3(0.2, 1.0, 0.24), Vector3(0.86, 0.55, -0.15), pit, Vector3(0, 0, -10))
	_box(self, Vector3(1.75, 0.12, 0.18), Vector3(0.0, 1.08, -1.05), pit)

	_build_interior(pit, amber, emit)


func _build_interior(pit: Material, amber: Material, emit: Material) -> void:
	_interior = Node3D.new()
	_interior.name = "CockpitInterior"
	add_child(_interior)
	_box(_interior, Vector3(1.85, 0.14, 3.3), Vector3(0.0, -0.04, -0.65), pit)
	_box(_interior, Vector3(1.9, 0.42, 0.85), Vector3(0.0, 0.2, -1.82), pit) # dash body
	_box(_interior, Vector3(1.9, 0.1, 0.7), Vector3(0.0, 0.44, -1.72), pit) # hood ~20% FOV
	_box(_interior, Vector3(0.66, 0.14, 0.52), Vector3(0.0, 0.12, -0.55), pit)
	_box(_interior, Vector3(0.66, 0.78, 0.14), Vector3(0.0, 0.52, -0.26), pit)
	_box(_interior, Vector3(0.34, 0.26, 1.6), Vector3(-0.86, 0.14, -0.9), pit)
	_box(_interior, Vector3(0.34, 0.26, 1.6), Vector3(0.86, 0.14, -0.9), pit)
	_box(_interior, Vector3(0.09, 0.5, 0.09), Vector3(-0.24, 0.28, -1.32), pit)
	_box(_interior, Vector3(0.16, 0.05, 0.12), Vector3(-0.24, 0.54, -1.32), pit)

	# Recessed circular radar
	var well := CSGCylinder3D.new()
	well.radius = 0.26
	well.height = 0.05
	well.sides = 20
	well.position = Vector3(0.0, 0.43, -2.12)
	well.material = Palette.groove
	_interior.add_child(well)
	for r in [0.23, 0.16, 0.08]:
		var ring := CSGTorus3D.new()
		ring.inner_radius = r - 0.012
		ring.outer_radius = r
		ring.sides = 20
		ring.ring_sides = 6
		ring.position = Vector3(0.0, 0.455, -2.12)
		ring.material = amber
		_interior.add_child(ring)
	_box(_interior, Vector3(0.42, 0.008, 0.012), Vector3(0.0, 0.458, -2.12), amber)
	_box(_interior, Vector3(0.012, 0.008, 0.42), Vector3(0.0, 0.458, -2.12), amber)
	_box(_interior, Vector3(0.04, 0.03, 0.04), Vector3(0.0, 0.46, -2.12), emit)

	# Amber bar readouts flanking radar
	for i in 5:
		var w := 0.42 - float(i) * 0.05
		_box(_interior, Vector3(w, 0.03, 0.018), Vector3(-0.62, 0.34 - float(i) * 0.045, -2.14), amber)
		_box(_interior, Vector3(w * 0.85, 0.03, 0.018), Vector3(0.62, 0.34 - float(i) * 0.045, -2.14), amber)
	_box(_interior, Vector3(0.1, 0.04, 0.04), Vector3(-0.82, 0.28, -1.98), emit)
	_box(_interior, Vector3(0.1, 0.04, 0.04), Vector3(-0.68, 0.28, -1.98), emit)
	_box(_interior, Vector3(0.1, 0.04, 0.04), Vector3(0.7, 0.28, -1.98), emit)

	var pit_light := OmniLight3D.new()
	pit_light.light_color = Palette.AMBER
	pit_light.light_energy = 0.32
	pit_light.omni_range = 2.2
	pit_light.omni_attenuation = 1.7
	pit_light.position = Vector3(0.0, 0.58, -1.15)
	pit_light.shadow_enabled = false
	_interior.add_child(pit_light)


func _delta_wing(side: float, hull: Material, amber: Material) -> void:
	var p := CSGPolygon3D.new()
	p.mode = CSGPolygon3D.MODE_DEPTH
	p.depth = 0.15
	p.polygon = PackedVector2Array([
		Vector2(0.2 * side, -1.55),
		Vector2(6.35 * side, 0.15),
		Vector2(6.05 * side, 1.05),
		Vector2(5.55 * side, 1.25),
		Vector2(0.2 * side, 2.55),
	])
	p.rotation_degrees = Vector3(-90, 0, 0)
	p.position = Vector3(1.05 * side, -0.14, 0.15)
	p.material = hull
	p.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	add_child(p)
	_box(self, Vector3(1.7, 0.045, 0.07), Vector3(4.6 * side, -0.04, -0.55), amber, Vector3(0, 16.0 * side, 0))
	_box(self, Vector3(0.7, 0.2, 1.1), Vector3(6.0 * side, -0.02, 1.15), Palette.hull_matte)


func _box(parent: Node, size: Vector3, pos: Vector3, mat: Material, rot_deg: Vector3 = Vector3.ZERO) -> CSGBox3D:
	var b := CSGBox3D.new()
	b.size = size
	b.position = pos
	b.rotation_degrees = rot_deg
	b.material = mat
	b.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	parent.add_child(b)
	return b


func _cyl(parent: Node, radius: float, height: float, pos: Vector3, mat: Material, rot_deg: Vector3, sides: int) -> CSGCylinder3D:
	var c := CSGCylinder3D.new()
	c.radius = radius
	c.height = height
	c.sides = sides
	c.position = pos
	c.rotation_degrees = rot_deg
	c.material = mat
	c.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	parent.add_child(c)
	return c


func _omni(parent: Node, pos: Vector3, energy: float, rng: float) -> OmniLight3D:
	var o := OmniLight3D.new()
	o.light_color = Color(1.0, 0.5, 0.12)
	o.light_energy = energy
	o.omni_range = rng
	o.omni_attenuation = 1.85
	o.position = pos
	o.shadow_enabled = false
	parent.add_child(o)
	return o


func _engine_sprite(parent: Node, pos: Vector3) -> Sprite3D:
	var s := Sprite3D.new()
	s.texture = Palette.glow_tex
	s.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	s.pixel_size = 0.05
	s.modulate = Color(1.0, 0.55, 0.16, 0.85)
	s.position = pos
	s.shaded = false
	s.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
	s.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	parent.add_child(s)
	return s


func _nozzle(parent: Node, pos: Vector3, hull: Material, matte: Material) -> void:
	_cyl(parent, 0.38, 1.35, pos, hull, Vector3(90, 0, 0), 14)
	_cyl(parent, 0.44, 0.14, pos + Vector3(0, 0, 0.68), matte, Vector3(90, 0, 0), 12)
	_cyl(parent, 0.24, 0.32, pos + Vector3(0, 0, 0.78), Palette.engine_core, Vector3(90, 0, 0), 12)
	_nozzle_lights.append(_omni(parent, pos + Vector3(0, 0, 0.9), 2.8, 8.0))
	_nozzle_glows.append(_engine_sprite(parent, pos + Vector3(0, 0, 0.98)))
	var p := GPUParticles3D.new()
	p.amount = 48
	p.lifetime = 1.15
	p.preprocess = 0.2
	p.visibility_aabb = AABB(Vector3(-4, -4, -2), Vector3(8, 8, 28))
	p.position = pos + Vector3(0, 0, 0.85)
	var pm := ParticleProcessMaterial.new()
	pm.direction = Vector3(0, 0, 1)
	pm.spread = 3.5
	pm.initial_velocity_min = 10.0
	pm.initial_velocity_max = 18.0
	pm.gravity = Vector3.ZERO
	pm.scale_min = 0.25
	pm.scale_max = 0.7
	pm.color = Color(1.0, 0.55, 0.16, 0.9)
	pm.color_ramp = _trail_ramp()
	p.process_material = pm
	var quad := QuadMesh.new()
	quad.size = Vector2(0.42, 1.55)
	p.draw_pass_1 = quad
	p.material_override = Palette.trail
	parent.add_child(p)
	_trails.append(p)


func _trail_ramp() -> GradientTexture1D:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.35, 1.0])
	g.colors = PackedColorArray([
		Color(1.0, 0.85, 0.45, 1.0),
		Color(1.0, 0.4, 0.08, 0.7),
		Color(1.0, 0.2, 0.02, 0.0)
	])
	var t := GradientTexture1D.new()
	t.gradient = g
	t.width = 64
	return t
