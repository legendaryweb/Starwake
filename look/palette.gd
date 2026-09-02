extends Node

const AMBER := Color(1.0, 0.62, 0.16)
const AMBER_DIM := Color(0.72, 0.40, 0.08)
const HULL := Color(0.055, 0.058, 0.064)
const VOID := Color(0.004, 0.006, 0.012)

var hull: StandardMaterial3D
var hull_matte: StandardMaterial3D
var groove: StandardMaterial3D
var cockpit: StandardMaterial3D
var glass: StandardMaterial3D
var amber_unlit: StandardMaterial3D
var amber_emit: StandardMaterial3D
var engine_core: StandardMaterial3D
var rock: StandardMaterial3D
var drone: StandardMaterial3D
var drone_eye: StandardMaterial3D
var bolt: StandardMaterial3D
var pickup: StandardMaterial3D
var grow_mat: StandardMaterial3D
var glow_tex: GradientTexture2D
var dust: StandardMaterial3D
var trail: StandardMaterial3D
var nebula_puff: StandardMaterial3D
var nebula_shell_purple: StandardMaterial3D
var nebula_shell_orange: StandardMaterial3D


func _ready() -> void:
	hull = _pbr(HULL, 0.42, 0.48)
	hull_matte = _pbr(Color(0.018, 0.019, 0.022), 0.22, 0.7)
	groove = _pbr(Color(0.01, 0.011, 0.013), 0.08, 0.92)
	cockpit = _pbr(Color(0.014, 0.015, 0.017), 0.06, 0.88)
	glass = _pbr(Color(0.04, 0.07, 0.09, 0.08), 0.08, 0.04)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.cull_mode = BaseMaterial3D.CULL_DISABLED
	amber_unlit = _unlit(AMBER)
	amber_emit = _emit(Color(0.16, 0.06, 0.012), AMBER, 3.8)
	engine_core = _unlit(Color(1.0, 0.62, 0.22))
	engine_core.emission_enabled = true
	engine_core.emission = Color(1.0, 0.40, 0.05)
	engine_core.emission_energy_multiplier = 3.2
	rock = _pbr(Color(0.048, 0.042, 0.04), 0.18, 0.78)
	drone = _pbr(Color(0.04, 0.045, 0.055), 0.45, 0.42)
	drone_eye = _emit(Color(0.12, 0.05, 0.02), AMBER, 2.8)
	bolt = _unlit(AMBER)
	bolt.emission_enabled = true
	bolt.emission = AMBER
	bolt.emission_energy_multiplier = 3.2
	pickup = _emit(Color(0.18, 0.07, 0.02), AMBER, 5.2)
	grow_mat = _emit(Color(0.12, 0.05, 0.02), Color(1.0, 0.55, 0.14), 4.4)
	glow_tex = _radial()
	dust = _unlit(Color(1.0, 0.75, 0.35, 0.55))
	dust.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	dust.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	dust.vertex_color_use_as_albedo = true
	dust.emission_enabled = true
	dust.emission = Color(1.0, 0.55, 0.2)
	dust.emission_energy_multiplier = 0.9
	dust.albedo_texture = glow_tex
	trail = _unlit(Color(1.0, 0.48, 0.12, 0.8))
	trail.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	trail.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	trail.emission_enabled = true
	trail.emission = Color(1.0, 0.4, 0.08)
	trail.emission_energy_multiplier = 2.4
	trail.no_depth_test = false
	nebula_puff = _unlit(Color(0.7, 0.35, 0.55, 0.16))
	nebula_puff.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	nebula_puff.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	nebula_puff.vertex_color_use_as_albedo = true
	nebula_puff.emission_enabled = true
	nebula_puff.emission = Color(0.45, 0.18, 0.32)
	nebula_puff.emission_energy_multiplier = 0.45
	nebula_puff.no_depth_test = false
	nebula_puff.albedo_texture = glow_tex
	nebula_shell_purple = _cloud_shell(Color(0.50, 0.20, 0.62, 0.11))
	nebula_shell_orange = _cloud_shell(Color(0.78, 0.38, 0.12, 0.10))


func _pbr(albedo: Color, metallic: float, roughness: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = albedo
	m.metallic = metallic
	m.roughness = roughness
	m.specular_mode = BaseMaterial3D.SPECULAR_SCHLICK_GGX
	return m


func _unlit(col: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = col
	return m


func _emit(albedo: Color, emission: Color, energy: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = albedo
	m.emission_enabled = true
	m.emission = emission
	m.emission_energy_multiplier = energy
	m.roughness = 0.48
	return m


func _cloud_shell(col: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = col
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.emission_enabled = true
	m.emission = Color(col.r, col.g, col.b)
	m.emission_energy_multiplier = 0.18
	return m


func _radial() -> GradientTexture2D:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.35, 1.0])
	g.colors = PackedColorArray([
		Color(1.0, 0.72, 0.28, 1.0),
		Color(1.0, 0.4, 0.08, 0.55),
		Color(1.0, 0.25, 0.02, 0.0)
	])
	var t := GradientTexture2D.new()
	t.gradient = g
	t.width = 128
	t.height = 128
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(0.5, 0.02)
	return t
