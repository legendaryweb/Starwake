extends Node3D
class_name Arena

## Forward corridor: teal gas LEFT, amber fire RIGHT, asteroid lane, dust.

const LANE := 15.0
const LENGTH := 2100.0


func _ready() -> void:
	_env()
	_lights()
	_nebula()
	_dust()
	_asteroid_lane()
	_junk()
	var player := PlayerShip.new()
	player.name = "PlayerShip"
	player.position = Vector3(0, 0, 8)
	add_child(player)
	# Required hook: the corridor has to instance the escort spawner so pods
	# and the live wing exist. Spawner lives under escorts/.
	var escorts := EscortSpawner.new()
	escorts.name = "EscortSpawner"
	add_child(escorts)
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
	env.ambient_light_color = Color(0.16, 0.22, 0.24)
	env.ambient_light_energy = 0.16
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 1.08
	env.glow_enabled = true
	env.glow_intensity = 1.35
	env.glow_bloom = 0.28
	env.glow_hdr_threshold = 0.85
	env.glow_hdr_scale = 2.6
	env.volumetric_fog_enabled = true
	env.volumetric_fog_density = 0.006
	env.volumetric_fog_albedo = Color(0.42, 0.38, 0.36)
	env.volumetric_fog_emission = Color(0.22, 0.16, 0.12)
	env.volumetric_fog_emission_energy = 0.55
	env.volumetric_fog_length = 280.0
	env.volumetric_fog_detail_spread = 2.0
	env.volumetric_fog_ambient_inject = 0.22
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.18
	env.adjustment_contrast = 1.12
	we.environment = env
	add_child(we)


func _lights() -> void:
	var sun := DirectionalLight3D.new()
	sun.name = "Sun"
	sun.light_color = Color(1.0, 0.58, 0.24)
	sun.light_energy = 1.35
	sun.shadow_enabled = false
	sun.position = Vector3(80, 70, 40)
	add_child(sun)
	sun.look_at(Vector3.ZERO, Vector3.UP)
	var fill := DirectionalLight3D.new()
	fill.name = "TealFill"
	fill.light_color = Color(0.2, 0.72, 0.7)
	fill.light_energy = 0.32
	fill.shadow_enabled = false
	fill.position = Vector3(-90, 20, -30)
	add_child(fill)
	fill.look_at(Vector3.ZERO, Vector3.UP)


func _nebula() -> void:
	# Teal / emerald LEFT
	_fog(Vector3(-95, 16, -480), Vector3(280, 170, 1500), Color(0.08, 0.9, 0.72), Color(0.06, 0.62, 0.52), 0.72, 2.4)
	_fog(Vector3(-150, -8, -1100), Vector3(240, 150, 900), Color(0.04, 0.75, 0.55), Color(0.03, 0.42, 0.36), 0.5, 1.8)
	# Fiery amber / orange RIGHT corridor
	_fog(Vector3(100, 14, -460), Vector3(300, 180, 1550), Color(1.0, 0.42, 0.08), Color(1.0, 0.32, 0.04), 0.68, 2.8)
	_fog(Vector3(78, 46, -180), Vector3(200, 130, 520), Color(1.0, 0.72, 0.22), Color(1.0, 0.5, 0.08), 0.42, 3.4)
	# Gold wash down the lane
	_fog(Vector3(10, 8, -900), Vector3(70, 50, 1600), Color(0.95, 0.55, 0.2), Color(0.8, 0.35, 0.08), 0.18, 1.2)
	# Magenta pocket deeper
	_fog(Vector3(-40, 25, -1700), Vector3(300, 180, 700), Color(0.75, 0.15, 0.45), Color(0.55, 0.05, 0.3), 0.42, 1.8)


func _fog(pos: Vector3, size: Vector3, albedo: Color, emission: Color, density: float, emit_e: float) -> void:
	var v := FogVolume.new()
	v.size = size
	v.shape = 0 # ellipsoid
	v.position = pos
	var m := FogMaterial.new()
	m.density = density
	m.albedo = albedo
	m.emission = Color(emission.r * emit_e, emission.g * emit_e, emission.b * emit_e)
	m.edge_fade = 0.55
	v.material = m
	add_child(v)


func _dust() -> void:
	_dust_cloud(Vector3(0, 0, -800), Vector3(70, 40, 1100), Color(1.0, 0.55, 0.18, 0.7), 900)
	_dust_cloud(Vector3(-60, 10, -700), Vector3(50, 35, 900), Color(0.25, 0.95, 0.8, 0.55), 500)
	_dust_cloud(Vector3(70, 5, -650), Vector3(55, 35, 900), Color(1.0, 0.35, 0.08, 0.65), 600)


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
	var z := 20.0
	while z < LENGTH:
		var count := 6 if z < 400.0 else 8
		if z > 900.0:
			count = 10
		for i in count:
			var ang := rng.randf() * TAU
			var rad := rng.randf_range(LANE + 2.0, LANE + 28.0)
			if rng.randf() < 0.14:
				rad = rng.randf_range(LANE * 0.55, LANE + 4.0)
			var pos := Vector3(cos(ang) * rad, sin(ang) * rad * 0.58, -z)
			var a := Asteroid.new()
			a.configure(rng.randf_range(2.0, 8.5), rng.randi())
			a.position = pos
			add_child(a)
		# Hero boulders framing the corridor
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
