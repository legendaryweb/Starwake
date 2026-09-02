extends Node3D
class_name Wing

## Owns the live wing: spawn, click-select in Command, apply pie orders.

var _player: Node3D
var _drones: Array[Escort] = []
var _selected: Escort


func setup(player: Node3D) -> void:
	_player = player


func _ready() -> void:
	SW.order_hold.connect(_on_hold)
	SW.order_flank.connect(_on_flank)
	SW.order_attack.connect(_on_attack)
	SW.gear_changed.connect(_sync_count)
	_sync_count()


func drones() -> Array[Escort]:
	return _drones


func selected_escort() -> Escort:
	return _selected


func _sync_count() -> void:
	if _player == null or not is_instance_valid(_player):
		return
	while _drones.size() < SW.escort_level:
		_launch()


func _launch() -> void:
	var e := Escort.new()
	var idx := _drones.size()
	e.name = "Escort_%d" % (idx + 1)
	e.bind(_player, idx)
	add_child(e)
	var behind := _player.global_transform.basis.z * 3.2
	e.global_position = e.flank_world() + behind + Vector3(0.0, 0.35, 0.0)
	e.global_basis = _player.global_basis
	e.command_flank()
	_drones.append(e)


func _unhandled_input(event: InputEvent) -> void:
	if not SW.is_command():
		return
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	if _over_ui():
		return
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var mouse := get_viewport().get_mouse_position()
	var from := cam.project_ray_origin(mouse)
	var to := from + cam.project_ray_normal(mouse) * 900.0
	var q := PhysicsRayQueryParameters3D.create(from, to)
	q.collision_mask = 4
	q.collide_with_areas = true
	q.collide_with_bodies = true
	var hit := get_world_3d().direct_space_state.intersect_ray(q)
	var picked: Escort = null
	if hit:
		var n: Object = hit.get("collider")
		if n is Escort:
			picked = n
		elif n is Node:
			picked = (n as Node).get_parent() as Escort
	if picked:
		_select(picked)
	else:
		_deselect()
	get_viewport().set_input_as_handled()


func _select(e: Escort) -> void:
	if _selected == e:
		return
	if _selected:
		_selected.set_selected(false)
	_selected = e
	_selected.set_selected(true)
	SW.escort_picked.emit(e)


func _deselect() -> void:
	if _selected:
		_selected.set_selected(false)
		_selected = null
		SW.escort_deselected.emit()


func _on_hold() -> void:
	if _selected:
		_selected.command_hold()


func _on_flank() -> void:
	if _selected:
		_selected.command_flank()


func _on_attack() -> void:
	if _selected:
		_selected.command_attack()


func _over_ui() -> bool:
	var h := get_viewport().gui_get_hovered_control()
	if h == null:
		return false
	return h is BaseButton or h is LineEdit
