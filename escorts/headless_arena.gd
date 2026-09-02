extends Node3D

## Headless check: launch a drone, Flank / Hold / Attack must actually move.
## Run: godot --headless --path . res://escorts/headless_arena.tscn

const FAIL := 1
const PASS := 0

var _player: CharacterBody3D
var _drone: Escort
var _junk: SpaceJunk
var _phase: String = "boot"
var _t: float = 0.0
var _hold_pos: Vector3
var _attack_start: float
var _code: int = PASS
var _reason: String = ""
var _done: bool = false


func _ready() -> void:
	_player = CharacterBody3D.new()
	_player.name = "PlayerShip"
	_player.motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	_player.position = Vector3(0, 0, 8)
	var pivot := Node3D.new()
	pivot.name = "PitchPivot"
	_player.add_child(pivot)
	add_child(_player)
	var spawner := EscortSpawner.new()
	spawner.name = "EscortSpawner"
	add_child(spawner)
	print("headless: tree ready")


func _process(delta: float) -> void:
	if _done:
		return
	_t += delta
	if Time.get_ticks_msec() > 15000 and _phase != "upgrade":
		_fail("timed out in phase " + _phase)
		_finish()
		return
	if _reason != "":
		_finish()
		return
	match _phase:
		"boot":
			if _t > 0.4:
				_launch_one()
				_phase = "wait_spawn"
				_t = 0.0
		"wait_spawn":
			_drone = _find_drone()
			if _drone:
				_player.velocity = Vector3(0, 0, -32)
				_drone.command_flank()
				_phase = "flank"
				_t = 0.0
				print("headless: drone spawned at ", _drone.global_position)
			elif _t > 2.0:
				_fail("drone did not spawn")
		"flank":
			_player.global_position += _player.velocity * delta
			if _t > 1.8:
				var err := _drone.global_position.distance_to(_drone.flank_world())
				print("headless: flank err ", err, " drone ", _drone.global_position, " slot ", _drone.flank_world())
				if err > 5.0:
					_fail("flank did not catch slot err=%.2f" % err)
					return
				_drone.command_hold()
				_hold_pos = _drone.hold_pos
				_player.velocity = Vector3(0, 0, -45)
				_phase = "hold"
				_t = 0.0
		"hold":
			_player.global_position += _player.velocity * delta
			if _t > 1.3:
				var drift := _drone.global_position.distance_to(_hold_pos)
				var player_moved := _player.global_position.distance_to(Vector3(0, 0, 8))
				print("headless: hold drift ", drift, " player moved ", player_moved)
				if drift > 4.0:
					_fail("hold drifted %.2f" % drift)
					return
				if player_moved < 20.0:
					_fail("test player did not move during hold")
					return
				_junk = SpaceJunk.new()
				_junk.configure(0, 1)
				add_child(_junk)
				_junk.global_position = _drone.global_position + Vector3(0, 0, -28)
				_drone.command_attack()
				_attack_start = _drone.global_position.distance_to(_junk.global_position)
				_phase = "attack"
				_t = 0.0
		"attack":
			if not is_instance_valid(_junk):
				print("headless: attack destroyed junk (start dist ", _attack_start, ")")
				_launch_one()
				_phase = "upgrade"
				_t = 0.0
			elif _t > 1.6:
				var d := _drone.global_position.distance_to(_junk.global_position)
				print("headless: attack ", _attack_start, " -> ", d, " order ", _drone.order_label())
				if d >= _attack_start - 6.0:
					_fail("attack did not close on junk")
					return
				_launch_one()
				_phase = "upgrade"
				_t = 0.0
		"upgrade":
			if _t > 0.3:
				var n := _count_drones()
				print("headless: wing size ", n)
				if n < 2:
					_fail("second drone did not launch")
					return
				print("headless: OK")
				_finish()


func _find_drone() -> Escort:
	var nodes := get_tree().get_nodes_in_group("escorts")
	if nodes.size() > 0:
		return nodes[0] as Escort
	return null


func _count_drones() -> int:
	return get_tree().get_nodes_in_group("escorts").size()


func _launch_one() -> void:
	var wings := get_tree().get_nodes_in_group("escort_wing")
	if not wings.is_empty() and wings[0] is Wing:
		(wings[0] as Wing).launch_one()


func _fail(msg: String) -> void:
	_reason = msg
	_code = FAIL
	print("headless FAIL: ", msg)


func _finish() -> void:
	_done = true
	if _code != PASS:
		push_error(_reason)
	get_tree().quit(_code)
