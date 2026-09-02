extends Node3D
class_name ShipVisual

## Charcoal delta fighter. Grows nose-to-tail. Dual engines, canted tails, intakes.

var growth: int = 0
var gun_power: int = 0
var _thrust: float = 0.0
var _gear: int = 1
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
	apply_guns(0)


func set_thrust(amount: float, gear: int = 1) -> void:
	_thrust = clampf(amount, 0.0, 1.0)
	_gear = clampi(gear, 1, 3)


func set_zoom(zoom_t: float) -> void:
	if _interior:
		_interior.visible = zoom_t < 0.14


func apply_growth(level: int) -> void:
	growth = clampi(level, 0, MAX_SEGS)
	for i in _segs.size():
		_segs[i].visible = i < growth
	if _stern:
		_stern.position.z = SEG_LEN * float(growth)
	_refresh_guns()


func apply_guns(level: int) -> void:
	gun_power = clampi(level, 0, 4)
	_refresh_guns()


func _refresh_guns() -> void:
	if _gun_root == null:
		return
	var s := 1.0 + 0.18 * float(growth) + 0.34 * float(gun_power)
	_gun_root.scale = Vector3(s, s, 1.0 + 0.22 * float(growth) + 0.42 * float(gun_power))


func gun_scale() -> float:
	return 1.0 + 0.2 * float(growth) + 0.45 * float(gun_power)


func _process(_delta: float) -> void:
	# Idle is a dim ember. Thrust + higher SPD gear fans a brighter, faster flame.
	var heat := _thrust * (0.55 + 0.18 * float(_gear))
	for o in _nozzle_lights:
		o.light_energy = 0.16 + heat * 2.4
		o.omni_range = 1.8 + heat * 2.2
	for g in _nozzle_glows:
		g.pixel_size = 0.010 + heat * 0.028
		g.modulate.a = 0.18 + heat * 0.78
	for t in _trails:
		t.amount_ratio = 0.05 + heat * 0.95
		var pm := t.process_material as ParticleProcessMaterial
		if pm:
			pm.initial_velocity_min = 4.0 + _thrust * (10.0 + float(_gear) * 6.0)
			pm.initial_velocity_max = 7.0 + _thrust * (18.0 + float(_gear) * 10.0)
			pm.scale_min = 0.16 + heat * 0.22
			pm.scale_max = 0.28 + heat * 0.40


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

	# Growth inserts (hidden until grown) — lengthen mid-body as add-on plates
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
		_box(seg, Vector3(2.12, 0.08, 0.1), Vector3(0.0, 0.38, -SEG_LEN * 0.42), amber)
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

	# Guns on the cowl — scale with growth and GUN clicks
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
	glass.scale = Vector3(0.82, 0.55, 1.28)
	glass.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	add_child(glass)

	# Thick canopy struts — frame the glass, stay out of the eye line
	_box(self, Vector3(0.22, 0.95, 0.32), Vector3(-0.92, 0.62, -1.95), pit, Vector3(10, 14, 12))
	_box(self, Vector3(0.22, 0.95, 0.32), Vector3(0.92, 0.62, -1.95), pit, Vector3(10, -14, -12))
	_box(self, Vector3(0.16, 0.72, 0.2), Vector3(-0.9, 0.58, -0.2), pit, Vector3(0, 0, 10))
	_box(self, Vector3(0.16, 0.72, 0.2), Vector3(0.9, 0.58, -0.2), pit, Vector3(0, 0, -10))
	_box(self, Vector3(1.55, 0.1, 0.16), Vector3(0.0, 1.12, -1.05), pit)

	_build_interior(pit, amber, emit)

	var key := OmniLight3D.new()
	key.name = "HullKey"
	key.light_color = Color(1.0, 0.78, 0.55)
	key.light_energy = 1.15
	key.omni_range = 14.0
	key.omni_attenuation = 1.4
	key.position = Vector3(0.0, 4.2, -1.2)
	key.shadow_enabled = false
	add_child(key)
	var rim := OmniLight3D.new()
	rim.name = "HullRim"
	rim.light_color = Color(0.55, 0.32, 0.85)
	rim.light_energy = 0.55
	rim.omni_range = 16.0
	rim.shadow_enabled = false
	rim.position = Vector3(0.0, 1.6, 5.5)
	add_child(rim)


func _build_interior(pit: Material, amber: Material, emit: Material) -> void:
	# Dashboard lives UNDER the canopy camera (eye at ~y 0.88, z -1.58).
	_interior = Node3D.new()
	_interior.name = "CockpitInterior"
	add_child(_interior)

	# Floor / seat pan, well below the eye
	_box(_interior, Vector3(1.7, 0.1, 2.4), Vector3(0.0, -0.22, -1.15), pit)
	_box(_interior, Vector3(0.7, 0.12, 0.7), Vector3(0.0, -0.08, -0.85), pit) # seat cushion
	_box(_interior, Vector3(0.72, 0.55, 0.12), Vector3(0.0, 0.18, -0.48), pit) # seat back, behind the eye

	# Low dash lip ahead of the seat — under the windshield, not in it
	_box(_interior, Vector3(1.7, 0.22, 0.7), Vector3(0.0, 0.08, -2.18), pit)
	_box(_interior, Vector3(1.65, 0.04, 0.55), Vector3(0.0, 0.20, -2.22), pit)

	# Recessed radar on the dash face
	var well := CSGCylinder3D.new()
	well.radius = 0.18
	well.height = 0.04
	well.sides = 16
	well.position = Vector3(0.0, 0.23, -2.28)
	well.rotation_degrees = Vector3(72, 0, 0)
	well.material = Palette.groove
	_interior.add_child(well)
	for r in [0.16, 0.10]:
		var ring := CSGTorus3D.new()
		ring.inner_radius = r - 0.01
		ring.outer_radius = r
		ring.sides = 16
		ring.ring_sides = 6
		ring.position = Vector3(0.0, 0.245, -2.27)
		ring.rotation_degrees = Vector3(72, 0, 0)
		ring.material = amber
		_interior.add_child(ring)
	_box(_interior, Vector3(0.04, 0.025, 0.04), Vector3(0.0, 0.25, -2.26), emit)

	# Amber bar readouts flanking radar, still on the dash
	for i in 4:
		var w := 0.28 - float(i) * 0.04
		_box(_interior, Vector3(w, 0.02, 0.014), Vector3(-0.52, 0.18 - float(i) * 0.03, -2.24), amber)
		_box(_interior, Vector3(w * 0.85, 0.02, 0.014), Vector3(0.52, 0.18 - float(i) * 0.03, -2.24), amber)
	_box(_interior, Vector3(0.08, 0.03, 0.03), Vector3(-0.7, 0.16, -2.1), emit)
	_box(_interior, Vector3(0.08, 0.03, 0.03), Vector3(0.7, 0.16, -2.1), emit)

	# Side consoles, low
	_box(_interior, Vector3(0.28, 0.16, 1.2), Vector3(-0.78, 0.02, -1.35), pit)
	_box(_interior, Vector3(0.28, 0.16, 1.2), Vector3(0.78, 0.02, -1.35), pit)

	var pit_light := OmniLight3D.new()
	pit_light.light_color = Palette.AMBER
	pit_light.light_energy = 0.18
	pit_light.omni_range = 1.6
	pit_light.omni_attenuation = 1.7
	pit_light.position = Vector3(0.0, 0.42, -1.7)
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
	o.omni_attenuation = 2.1
	o.position = pos
	o.shadow_enabled = false
	parent.add_child(o)
	return o


func _engine_sprite(parent: Node, pos: Vector3) -> Sprite3D:
	var s := Sprite3D.new()
	s.texture = Palette.glow_tex
	s.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	s.pixel_size = 0.012
	s.modulate = Color(1.0, 0.55, 0.16, 0.35)
	s.position = pos
	s.shaded = false
	s.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
	s.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	parent.add_child(s)
	return s


func _nozzle(parent: Node, pos: Vector3, hull: Material, matte: Material) -> void:
	_cyl(parent, 0.32, 1.05, pos, hull, Vector3(90, 0, 0), 14)
	_cyl(parent, 0.36, 0.12, pos + Vector3(0, 0, 0.52), matte, Vector3(90, 0, 0), 12)
	_cyl(parent, 0.18, 0.22, pos + Vector3(0, 0, 0.62), Palette.engine_core, Vector3(90, 0, 0), 12)
	_nozzle_lights.append(_omni(parent, pos + Vector3(0, 0, 0.7), 0.35, 2.4))
	_nozzle_glows.append(_engine_sprite(parent, pos + Vector3(0, 0, 0.74)))
	var p := GPUParticles3D.new()
	p.amount = 36
	p.lifetime = 0.42
	p.preprocess = 0.08
	p.visibility_aabb = AABB(Vector3(-3, -3, -1), Vector3(6, 6, 12))
	p.position = pos + Vector3(0, 0, 0.68)
	p.amount_ratio = 0.05
	var pm := ParticleProcessMaterial.new()
	pm.direction = Vector3(0, 0, 1)
	pm.spread = 5.0
	pm.initial_velocity_min = 4.0
	pm.initial_velocity_max = 7.0
	pm.gravity = Vector3.ZERO
	pm.scale_min = 0.16
	pm.scale_max = 0.28
	pm.color = Color(1.0, 0.55, 0.16, 0.85)
	pm.color_ramp = _trail_ramp()
	p.process_material = pm
	var mesh := QuadMesh.new()
	mesh.size = Vector2(0.22, 0.48)
	p.draw_pass_1 = mesh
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
