extends Node


func _ready() -> void:
	_bind("toggle_mouse_capture", KEY_ESCAPE)
	_bind_mouse("fire", MOUSE_BUTTON_LEFT)
	_bind_mouse("thrust", MOUSE_BUTTON_RIGHT)
	_bind_mouse("toggle_command", MOUSE_BUTTON_MIDDLE)
	_bind_mouse("zoom_in", MOUSE_BUTTON_WHEEL_UP)
	_bind_mouse("zoom_out", MOUSE_BUTTON_WHEEL_DOWN)


func _bind(action: String, keycode: Key) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	var ev := InputEventKey.new()
	ev.physical_keycode = keycode
	ev.keycode = keycode
	if not _has_event(action, ev):
		InputMap.action_add_event(action, ev)


func _bind_mouse(action: String, button: MouseButton) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	var ev := InputEventMouseButton.new()
	ev.button_index = button
	if not _has_event(action, ev):
		InputMap.action_add_event(action, ev)


func _has_event(action: String, ev: InputEvent) -> bool:
	for existing in InputMap.action_get_events(action):
		if existing is InputEventKey and ev is InputEventKey:
			if existing.physical_keycode == ev.physical_keycode:
				return true
		elif existing is InputEventMouseButton and ev is InputEventMouseButton:
			if existing.button_index == ev.button_index:
				return true
	return false
