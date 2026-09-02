extends Node3D
class_name EscortSpawner

## Places escort pods in the corridor and owns the Wing that flies them.

var wing: Wing


func _ready() -> void:
	call_deferred("_boot")


func _boot() -> void:
	var player := _find_player()
	if player == null:
		push_warning("EscortSpawner: no PlayerShip in the arena.")
		return
	wing = Wing.new()
	wing.name = "Wing"
	wing.setup(player)
	add_child(wing)
	_scatter_pods()


func _find_player() -> Node3D:
	var n := get_parent()
	if n == null:
		n = get_tree().current_scene
	if n == null:
		return null
	for c in n.get_children():
		if c is PlayerShip:
			return c
	return n.find_child("PlayerShip", true, false) as Node3D


func _scatter_pods() -> void:
	var host := get_parent()
	if host == null:
		host = self
	# First pod is just ahead of spawn so F5 play can collect immediately.
	var spots: Array[Vector3] = [
		Vector3(2.8, 0.5, -14.0),
		Vector3(-4.5, 1.2, -96.0),
		Vector3(5.0, -0.4, -210.0),
		Vector3(-2.8, 1.6, -380.0),
	]
	for i in spots.size():
		var p := EscortPickup.new()
		p.name = "EscortPod_%d" % (i + 1)
		p.position = spots[i]
		host.add_child(p)
