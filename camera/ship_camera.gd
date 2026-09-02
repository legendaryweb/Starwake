extends Node3D
class_name ShipCamera

## One zoom rig. 0 = canopy seat, 0.35 = 45° chase, 1 = far boom.

@export var zoom_t: float = 0.35
var extra_back: float = 0.0

const SEAT := Vector3(0.0, 0.88, -1.58)
const CHASE := Vector3(0.0, 11.2, 11.2) # 45° above and behind, looking down
const FAR := Vector3(0.0, 34.0, 46.0)
const CHASE_T := 0.35

var _shown: float = 0.35
var cam: Camera3D


func _ready() -> void:
	zoom_t = CHASE_T
	_shown = CHASE_T
	cam = Camera3D.new()
	cam.name = "Camera3D"
	cam.current = true
	cam.fov = 68.0
	cam.near = 0.05
	cam.far = 6500.0
	add_child(cam)
	position = boom_position(_shown)
	rotation = Vector3.ZERO


func add_scroll(dir: float) -> void:
	zoom_t = clampf(zoom_t + dir * 0.085, 0.0, 1.0)


func boom_position(t: float) -> Vector3:
	var chase := CHASE + Vector3(0, extra_back * 0.22, extra_back)
	var far := FAR + Vector3(0, extra_back * 0.55, extra_back * 1.6)
	if t <= CHASE_T:
		return SEAT.lerp(chase, t / CHASE_T)
	return chase.lerp(far, (t - CHASE_T) / (1.0 - CHASE_T))


func _process(delta: float) -> void:
	_shown = lerpf(_shown, zoom_t, 1.0 - exp(-delta * 7.5))
	position = boom_position(_shown)
	cam.fov = lerpf(62.0, 78.0, smoothstep(0.0, 1.0, _shown))
	if _shown < 0.08:
		# Seat: look straight out the canopy glass, not at the dash.
		cam.rotation = Vector3.ZERO
		rotation = Vector3.ZERO
	else:
		rotation = Vector3.ZERO
		var pivot := get_parent() as Node3D
		if pivot == null:
			return
		# Aim at the hull, slightly ahead, so the boom looks DOWN at the ship.
		var ahead := lerpf(1.6, 10.0, _shown)
		var look_pt := pivot.to_global(Vector3(0.0, 0.35, -ahead))
		cam.look_at(look_pt, pivot.global_transform.basis.y)
