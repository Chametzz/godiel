class_name Fighter
extends RigidBody3D

@export var id : int = 0
@export var fighter_one_material: Material
@export var fighter_two_material: Material

@export_category('Movement')
@export var move_force: float = 1400.0
@export var turn_speed: float = 3.2
@export var spin_speed: float = 20.0
@export var spin_impulse: float = 1000.0
@export var jump_impulse: float = 200.0 

@export_category("Wobble")
@export var upright_stiffness: float = 7500.0
@export var upright_damping: float = 1000.0

@export_category("Controls")
@export var control_device: FighterInput.ControlDevice = FighterInput.ControlDevice.WASD:
	set(value):
		control_device = value
		_sync_input_config()

@export var joypad_device: int = 0:
	set(value):
		joypad_device = value
		_sync_input_config()

@export_range(0.05, 0.9, 0.01) var stick_deadzone: float = 0.2:
	set(value):
		stick_deadzone = value
		_sync_input_config()

@onready var fighter_input: FighterInput = $'FighterInput'
@onready var arms_hinge: HingeJoint3D = $'HingeJoint3D'
@onready var floor_ray: RayCast3D = $'RayCast3D'


func _ready() -> void:
	$'MeshFace'.set_surface_override_material(0, fighter_one_material if id == 0 else fighter_two_material)
	
	contact_monitor = true
	max_contacts_reported = max(max_contacts_reported, 8)
	add_collision_exception_with($'Arms')
	if floor_ray != null:
		floor_ray.add_exception($'Arms')
	_sync_input_config()


func apply_control_profile(device: FighterInput.ControlDevice, joypad_id: int = 0) -> void:
	control_device = device
	joypad_device = joypad_id
	_sync_input_config()


func _sync_input_config() -> void:
	if fighter_input == null:
		fighter_input = get_node_or_null(^"FighterInput") as FighterInput
	if fighter_input != null:
		fighter_input.configure(control_device, joypad_device, stick_deadzone)


func _physics_process(delta: float) -> void:
	_handle_turning()
	_handle_movement()
	_handle_jump()
	if _is_on_floor():
		_apply_wobbly_upright_torque(delta)
	_apply_spin()


func _handle_turning() -> void:
	var turn_input := fighter_input.get_turn_axis() if fighter_input != null else 0.0
	angular_velocity.y = -turn_input * turn_speed


func _handle_movement() -> void:
	var axis := fighter_input.get_move_axis() if fighter_input != null else 0.0
	if is_zero_approx(axis):
		return

	var forward := -global_transform.basis.z
	forward.y = 0.0

	if forward.length_squared() < 0.0001:
		return

	forward = forward.normalized()
	apply_central_force(forward * axis * move_force)


func _handle_jump() -> void:
	var wants_jump := fighter_input.consume_jump_just_pressed() if fighter_input != null else false
	if wants_jump and _is_on_floor():
		# Reiniciamos un poco la velocidad vertical negativa por si está cayendo en una rampa
		linear_velocity.y = maxf(linear_velocity.y, 0.0)
		apply_central_impulse(Vector3.UP * jump_impulse)


func _is_on_floor() -> bool:
	var arms := get_node_or_null(^"Arms")
	for body in get_colliding_bodies():
		if body == arms:
			continue
		# Si tu piso está en la capa física 1 (ej. "world"), puedes filtrar así:
		if body is CollisionObject3D and (body as CollisionObject3D).get_collision_layer_value(1):
			return true
	return false


func _apply_wobbly_upright_torque(delta: float) -> void:
	if not _is_on_floor():
		return

	var current_up := global_transform.basis.y.normalized()
	var tilt_axis := current_up.cross(Vector3.UP)
	var tilt_angle := current_up.angle_to(Vector3.UP)

	var correction := tilt_axis * (tilt_angle * upright_stiffness) - angular_velocity * upright_damping# * delta
	correction.y = 0.0
	apply_torque(correction)


func _apply_spin() -> void:
	var axis := fighter_input.get_spin_axis() if fighter_input != null else 0.0
	arms_hinge.set_flag(HingeJoint3D.FLAG_ENABLE_MOTOR, true)
	arms_hinge.set_param(HingeJoint3D.PARAM_MOTOR_TARGET_VELOCITY, axis * spin_speed)
	arms_hinge.set_param(HingeJoint3D.PARAM_MOTOR_MAX_IMPULSE, spin_impulse)

signal fell_out(fighter: Fighter)

var _has_fallen: bool = false

func notify_fell_out() -> void:
	if _has_fallen:
		return
	_has_fallen = true
	fell_out.emit(self)
