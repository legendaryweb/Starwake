extends Node3D
class_name Cannon

var _cool: float = 0.0
var _next: int = 0


func fire(origin: Vector3, dir: Vector3, grow_scale: float) -> void:
	if _cool > 0.0:
		return
	var fp := SW.firepower_active
	_cool = 0.07 if fp else 0.16
	var bolt := Bolt.new()
	bolt.setup(origin, dir.normalized(), grow_scale, fp)
	var host := get_tree().current_scene
	host.add_child(bolt)


func _process(delta: float) -> void:
	_cool = maxf(0.0, _cool - delta)
