class_name FighterInput
extends Node

enum ControlDevice {
	WASD,
	ARROWS,
	GAMEPAD,
}

var control_device: ControlDevice = ControlDevice.WASD
var joypad_device: int = 0
var deadzone: float = 0.2

var _jump_was_pressed: bool = false


func configure(device: ControlDevice, joypad_id: int = 0, stick_deadzone: float = 0.2) -> void:
	control_device = device
	joypad_device = joypad_id
	deadzone = stick_deadzone
	_jump_was_pressed = false


func get_move_axis() -> float:
	match control_device:
		ControlDevice.WASD:
			return _axis_from_keys(KEY_S, KEY_W)
		ControlDevice.ARROWS:
			return _axis_from_keys(KEY_DOWN, KEY_UP)
		ControlDevice.GAMEPAD:
			var y := Input.get_joy_axis(joypad_device, JOY_AXIS_LEFT_Y)
			if absf(y) < deadzone:
				return 0.0
			return -y
	return 0.0


func get_turn_axis() -> float:
	match control_device:
		ControlDevice.WASD:
			return _axis_from_keys(KEY_A, KEY_D)
		ControlDevice.ARROWS:
			return _axis_from_keys(KEY_LEFT, KEY_RIGHT)
		ControlDevice.GAMEPAD:
			var x := Input.get_joy_axis(joypad_device, JOY_AXIS_LEFT_X)
			if absf(x) < deadzone:
				return 0.0
			return x
	return 0.0


func get_spin_axis() -> float:
	match control_device:
		ControlDevice.WASD:
			return _axis_from_keys(KEY_Q, KEY_E)
		ControlDevice.ARROWS:
			return _axis_from_keys(KEY_COMMA, KEY_PERIOD)
		ControlDevice.GAMEPAD:
			var cw := 1.0 if Input.is_joy_button_pressed(joypad_device, JOY_BUTTON_RIGHT_SHOULDER) or Input.get_joy_axis(joypad_device, JOY_AXIS_TRIGGER_RIGHT) else 0.0
			var ccw := 1.0 if Input.is_joy_button_pressed(joypad_device, JOY_BUTTON_LEFT_SHOULDER) or Input.get_joy_axis(joypad_device, JOY_AXIS_TRIGGER_LEFT) else 0.0
			return cw - ccw
	return 0.0


func consume_jump_just_pressed() -> bool:
	var pressed := _is_jump_pressed_raw()
	var just_pressed := pressed and not _jump_was_pressed
	_jump_was_pressed = pressed
	return just_pressed


func _is_jump_pressed_raw() -> bool:
	match control_device:
		ControlDevice.WASD:
			return Input.is_key_pressed(KEY_SPACE)
		ControlDevice.ARROWS:
			return Input.is_key_pressed(KEY_SHIFT)
		ControlDevice.GAMEPAD:
			return Input.is_joy_button_pressed(joypad_device, JOY_BUTTON_A)
	return false


func _axis_from_keys(negative_key: Key, positive_key: Key) -> float:
	var val := 0.0
	if Input.is_key_pressed(positive_key):
		val += 1.0
	if Input.is_key_pressed(negative_key):
		val -= 1.0
	return val
