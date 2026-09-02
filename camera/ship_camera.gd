extends Node3D
class_name ShipCamera

## One zoom rig. 0 = seat, 0.35 = chase boom, 1 = far boom. Always sees this ship.

@export var zoom_t: float = 0.0
var extra_back: float = 0.0

const SEAT := Vector3(0.0, 0.50, -0.92)
const CHASE := Vector3(0.0, -1.55, 11.8) # slightly below / behind engines
const FAR := Vector3(0.0, -2.8, 48.0)
const CHASE_T := 0.35

var _shown: float = 0.0
var cam: Camera3D


func _ready() -> void:
	cam = Camera3D.new()
	cam.name = "Camera3D"
	cam.current = true
	cam.fov = 68.0
	cam.near = 0.08
	cam.far = 6500.0
	add_child(cam)
	position = SEAT
	rotation = Vector3.ZERO


func add_scroll(dir: float) -> void:
	zoom_t = clampf(zoom_t + dir * 0.085, 0.0, 1.0)


func boom_position(t: float) -> Vector3:
	var chase := CHASE + Vector3(0, extra_back * 0.12, extra_back)
	var far := FAR + Vector3(0, extra_back * 0.35, extra_back * 1.6)
	if t <= CHASE_T:
		return SEAT.lerp(chase, t / CHASE_T)
	return chase.lerp(far, (t - CHASE_T) / (1.0 - CHASE_T))


func _process(delta: float) -> void:
	_shown = lerpf(_shown, zoom_t, 1.0 - exp(-delta * 7.5))
	position = boom_position(_shown)
	cam.fov = lerpf(66.0, 80.0, smoothstep(0.0, 1.0, _shown))
	if _shown < 0.07:
		cam.rotation = Vector3.ZERO
		rotation = Vector3.ZERO
	else:
		rotation = Vector3.ZERO
		var pivot := get_parent() as Node3D
		if pivot == null:
			return
		var ahead := lerpf(6.0, 22.0, _shown)
		var look_pt := pivot.to_global(Vector3(0.0, 1.1, -ahead))
		cam.look_at(look_pt, pivot.global_transform.basis.y)
