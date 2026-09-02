extends Node3D
class_name Arena

## Forward corridor: purple/orange nebula you fly through, asteroid lane, dust.

const LANE := 15.0
const LENGTH := 2100.0

var _cloud_tex: NoiseTexture3D


func _ready() -> void:
	_env()
	_lights()
	_nebula()
	_dust()
	_asteroid_lane()
	_junk()
	_pickups()
	var player := PlayerShip.new()
	player.name = "PlayerShip"
	player.position = Vector3(0, 0, 8)
	add_child(player)
	var hud := Hud.new()
	add_child(hud)


func _env() -> void:
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sm := ShaderMaterial.new()
	sm.shader = load("res://look/star_sky.gdshader")
	sky.sky_material = sm
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.22, 0.14, 0.20)
	env.ambient_light_energy = 0.22
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 0.92
	env.glow_enabled = true
	env.glow_intensity = 0.32
	env.glow_bloom = 0.04
	env.glow_hdr_threshold = 1.15
	env.glow_hdr_scale = 1.4
	env.volumetric_fog_enabled = true
	env.volumetric_fog_density = 0.014
	env.volumetric_fog_albedo = Color(0.42, 0.22, 0.34)
	env.volumetric_fog_emission = Color(0.18, 0.08, 0.12)
	env.volumetric_fog_emission_energy = 0.18
	env.volumetric_fog_length = 220.0
	env.volumetric_fog_detail_spread = 2.0
	env.volumetric_fog_ambient_inject = 0.18
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.12
	env.adjustment_contrast = 1.06
	we.environment = env
	add_child(we)


func _lights() -> void:
	var sun := DirectionalLight3D.new()
	sun.name = "Sun"
	sun.light_color = Color(1.0, 0.62, 0.38)
	sun.light_energy = 0.48
	sun.shadow_enabled = false
	sun.position = Vector3(80, 70, 40)
	add_child(sun)
	sun.look_at(Vector3.ZERO, Vector3.UP)
	var fill := DirectionalLight3D.new()
	fill.name = "VioletFill"
	fill.light_color = Color(0.42, 0.22, 0.62)
	fill.light_energy = 0.22
	fill.shadow_enabled = false
	fill.position = Vector3(-90, 20, -30)
	add_child(fill)
	fill.look_at(Vector3.ZERO, Vector3.UP)


func _nebula() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 90210
	var use_fog := RenderingServer.get_rendering_device() != null
	# Layered clouds you actually fly through. Closer = denser.
	var z := -16.0
	while z > -LENGTH:
		var dist := absf(z)
		var denser := dist < 420.0
		var count := 3 if denser else 2
		for i in count:
			var side := -1.0 if rng.randf() < 0.5 else 1.0
			var purple := rng.randf() < 0.55
			var pos := Vector3(
				side * rng.randf_range(2.0, 48.0),
				rng.randf_range(-14.0, 16.0),
				z + rng.randf_range(-14.0, 14.0)
			)
			var radius := rng.randf_range(14.0, 28.0) if denser else rng.randf_range(18.0, 36.0)
			_cloud_ball(pos, radius, purple)
			if use_fog:
				var size := Vector3(radius * 2.2, radius * 1.6, radius * 2.4)
				var density := (0.07 if denser else 0.04) * rng.randf_range(0.7, 1.15)
				if purple:
					_fog_cell(pos, size, Color(0.42, 0.16, 0.55), Color(0.28, 0.08, 0.36), density, 0.18)
				else:
					_fog_cell(pos, size, Color(0.72, 0.32, 0.10), Color(0.55, 0.18, 0.05), density, 0.16)
		z -= rng.randf_range(48.0 if denser else 80.0, 78.0 if denser else 120.0)
	_nebula_puffs()


func _cloud_ball(pos: Vector3, radius: float, purple: bool) -> void:
	var s := CSGSphere3D.new()
	s.radius = radius
	s.radial_segments = 12
	s.rings = 8
	s.position = pos
	s.material = Palette.nebula_shell_purple if purple else Palette.nebula_shell_orange
	s.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	add_child(s)


func _fog_cell(pos: Vector3, size: Vector3, albedo: Color, emission: Color, density: float, emit_e: float) -> void:
	var v := FogVolume.new()
	v.size = size
	v.shape = RenderingServer.FOG_VOLUME_SHAPE_ELLIPSOID
	v.position = pos
	var m := FogMaterial.new()
	m.density = density
	m.albedo = albedo
	m.emission = Color(emission.r * emit_e, emission.g * emit_e, emission.b * emit_e)
	m.edge_fade = 0.72
	m.density_texture = _nebula_noise()
	v.material = m
	add_child(v)


func _nebula_noise() -> NoiseTexture3D:
	if _cloud_tex:
		return _cloud_tex
	var n := FastNoiseLite.new()
	n.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	n.frequency = 0.045
	n.fractal_octaves = 3
	n.seed = 44
	var t := NoiseTexture3D.new()
	t.width = 32
	t.height = 32
	t.depth = 32
	t.seamless = true
	t.noise = n
	_cloud_tex = t
	return t


func _nebula_puffs() -> void:
	_puff_field(Vector3(0, 4, -240), Vector3(55, 28, 280), Color(0.62, 0.22, 0.48, 0.16), 220)
	_puff_field(Vector3(-28, 2, -180), Vector3(40, 22, 220), Color(0.38, 0.14, 0.55, 0.18), 180)
	_puff_field(Vector3(32, 6, -200), Vector3(42, 24, 240), Color(0.85, 0.38, 0.12, 0.14), 180)
	_puff_field(Vector3(0, 0, -900), Vector3(80, 40, 700), Color(0.5, 0.2, 0.4, 0.10), 260)


func _puff_field(pos: Vector3, extents: Vector3, col: Color, amount: int) -> void:
	var p := GPUParticles3D.new()
	p.position = pos
	p.amount = amount
	p.lifetime = 14.0
	p.preprocess = 6.0
	p.visibility_aabb = AABB(-extents, extents * 2.0)
	p.amount_ratio = 1.0
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = extents
	pm.gravity = Vector3.ZERO
	pm.initial_velocity_min = 0.05
	pm.initial_velocity_max = 0.45
	pm.direction = Vector3(0.08, 0.04, 0.2)
	pm.spread = 180.0
	pm.scale_min = 6.0
	pm.scale_max = 16.0
	pm.color = col
	p.process_material = pm
	var quad := QuadMesh.new()
	quad.size = Vector2(1.0, 1.0)
	p.draw_pass_1 = quad
	p.material_override = Palette.nebula_puff
	add_child(p)


func _dust() -> void:
	_dust_cloud(Vector3(0, 0, -180), Vector3(22, 14, 260), Color(1.0, 0.55, 0.22, 0.45), 420)
	_dust_cloud(Vector3(-18, 4, -220), Vector3(18, 12, 240), Color(0.55, 0.25, 0.7, 0.4), 280)
	_dust_cloud(Vector3(20, 2, -200), Vector3(18, 12, 240), Color(1.0, 0.4, 0.12, 0.4), 280)


func _dust_cloud(pos: Vector3, extents: Vector3, col: Color, amount: int) -> void:
	var p := GPUParticles3D.new()
	p.position = pos
	p.amount = amount
	p.lifetime = 9.0
	p.preprocess = 4.0
	p.visibility_aabb = AABB(-extents, extents * 2.0)
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = extents
	pm.gravity = Vector3.ZERO
	pm.initial_velocity_min = 0.2
	pm.initial_velocity_max = 1.6
	pm.direction = Vector3(0.05, 0.02, 0.4)
	pm.spread = 180.0
	pm.scale_min = 0.08
	pm.scale_max = 0.28
	pm.color = col
	p.process_material = pm
	var quad := QuadMesh.new()
	quad.size = Vector2(0.7, 0.7)
	p.draw_pass_1 = quad
	p.material_override = Palette.dust
	add_child(p)


func _asteroid_lane() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 49823
	# A few rocks dead ahead so forward motion is readable on first thrust.
	for i in 4:
		var intro := Asteroid.new()
		intro.configure(rng.randf_range(1.6, 3.2), 100 + i)
		intro.position = Vector3(rng.randf_range(-4.5, 4.5), rng.randf_range(-2.2, 2.2), -28.0 - float(i) * 18.0)
		add_child(intro)
	var z := 20.0
	while z < LENGTH:
		var count := 6 if z < 400.0 else 8
		if z > 900.0:
			count = 10
		for i in count:
			var ang := rng.randf() * TAU
			var rad := rng.randf_range(LANE + 2.0, LANE + 28.0)
			if rng.randf() < 0.18:
				rad = rng.randf_range(4.0, LANE * 0.7)
			var pos := Vector3(cos(ang) * rad, sin(ang) * rad * 0.58, -z)
			var a := Asteroid.new()
			a.configure(rng.randf_range(2.0, 8.5), rng.randi())
			a.position = pos
			add_child(a)
		if int(z) % 140 < 22:
			for side in [-1, 1]:
				var hero := Asteroid.new()
				hero.configure(rng.randf_range(11.0, 18.0), rng.randi())
				hero.position = Vector3(side * (LANE + 22.0), rng.randf_range(-8, 10), -z)
				add_child(hero)
		z += rng.randf_range(16.0, 24.0)


func _junk() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	var z := 60.0
	while z < LENGTH:
		var j := SpaceJunk.new()
		j.configure(0 if rng.randf() < 0.7 else 1, rng.randi())
		var rad := rng.randf_range(0.0, LANE * 0.7)
		var ang := rng.randf() * TAU
		j.position = Vector3(cos(ang) * rad, sin(ang) * rad * 0.4, -z)
		add_child(j)
		z += rng.randf_range(28.0, 55.0)


func _pickups() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 313
	var kinds: Array[Pickup.Kind] = [
		Pickup.Kind.GROW, Pickup.Kind.FIREPOWER, Pickup.Kind.SPEED,
		Pickup.Kind.GROW, Pickup.Kind.FIREPOWER, Pickup.Kind.SPEED,
		Pickup.Kind.GROW, Pickup.Kind.FIREPOWER
	]
	var z := 36.0
	var i := 0
	while z < 900.0:
		var p := Pickup.new()
		p.configure(kinds[i % kinds.size()], rng.randf_range(0.9, 1.25), 1)
		var rad := rng.randf_range(0.0, 5.5)
		var ang := rng.randf() * TAU
		p.position = Vector3(cos(ang) * rad, sin(ang) * rad * 0.35, -z)
		add_child(p)
		z += rng.randf_range(48.0, 72.0)
		i += 1
