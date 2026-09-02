extends Node3D
class_name Cannon

var _cool: float = 0.0


func fire(origin: Vector3, dir: Vector3, grow_scale: float) -> void:
	if _cool > 0.0:
		return
	var gl := SW.gun_level
	_cool = 0.16 / (1.0 + 0.42 * float(gl))
	var host := get_tree().current_scene
	if host == null:
		host = get_tree().root
	var bolt := Bolt.new()
	host.add_child(bolt)
	bolt.setup(origin, dir.normalized(), grow_scale, gl)


func _process(delta: float) -> void:
	_cool = maxf(0.0, _cool - delta)
