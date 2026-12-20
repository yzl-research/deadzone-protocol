extends Node

func _ready() -> void:
	_bind_move_action(&"move_left", KEY_A, KEY_LEFT, JOY_AXIS_LEFT_X, -1.0)
	_bind_move_action(&"move_right", KEY_D, KEY_RIGHT, JOY_AXIS_LEFT_X, 1.0)
	_bind_move_action(&"move_up", KEY_W, KEY_UP, JOY_AXIS_LEFT_Y, -1.0)
	_bind_move_action(&"move_down", KEY_S, KEY_DOWN, JOY_AXIS_LEFT_Y, 1.0)
	_bind_action_with_joy(&"class_skill", KEY_SPACE, [JOY_BUTTON_A, JOY_BUTTON_RIGHT_SHOULDER])
	_bind_action_with_joy(&"class_ultimate", KEY_E, [JOY_BUTTON_Y, JOY_BUTTON_LEFT_SHOULDER])
	_bind_action_with_joy(&"pause_game", KEY_ESCAPE, [JOY_BUTTON_START])

func _bind_move_action(action_name: StringName, primary_key: Key, alt_key: Key, joy_axis: JoyAxis, axis_val: float) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name, 0.15)
	if InputMap.action_get_events(action_name).size() > 0:
		return

	var ev_primary: InputEventKey = InputEventKey.new()
	ev_primary.physical_keycode = primary_key
	InputMap.action_add_event(action_name, ev_primary)

	var ev_alt: InputEventKey = InputEventKey.new()
	ev_alt.physical_keycode = alt_key
	InputMap.action_add_event(action_name, ev_alt)

	var ev_joy: InputEventJoypadMotion = InputEventJoypadMotion.new()
	ev_joy.axis = joy_axis
	ev_joy.axis_value = axis_val
	InputMap.action_add_event(action_name, ev_joy)

func _bind_action_with_joy(action_name: StringName, key_code: Key, joy_buttons: Array[JoyButton]) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)
	if InputMap.action_get_events(action_name).size() > 0:
		return
	var ev: InputEventKey = InputEventKey.new()
	ev.physical_keycode = key_code
	InputMap.action_add_event(action_name, ev)
	for jb: JoyButton in joy_buttons:
		var ev_jb: InputEventJoypadButton = InputEventJoypadButton.new()
		ev_jb.button_index = jb
		InputMap.action_add_event(action_name, ev_jb)
