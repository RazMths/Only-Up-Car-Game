extends RigidBody2D

@export_group("Suspension")
@export_range(22,42) var extension := 32.0
@export var stiffness := 650.0
@export var damping := 130.0
@export_group("Drive")
@export var motor_torque := 88000.0
@export var brake_torque := 165000.0
@export var rolling_drag := 5400.0
@export var wheel_inertia := 850.0
@export var free_speed := 920.0
var debug := false
var was_moving := true
var automated := false
var throttle := 0.0
var boost := false
var steer := 0.0
var braking := false

func _physics_process(dt):
	# Layer 3 contains pass-through training pads. Ignore their vertical edges on ascent.
	set_collision_mask_value(3, linear_velocity.y >= -80)
	if not automated:
		boost = Input.is_action_pressed("boost")
		steer = Input.get_axis("pitch_left", "pitch_right")
		throttle = Input.get_axis("reverse", "forward")
		braking = Input.is_action_pressed("brake")
	for axle in [$Rear, $Front]:
		var ratio: float = axle.wheel.omega * 20 * signf(throttle) / free_speed
		var torque := throttle * motor_torque * clampf(1 - ratio, 0, 1)
		axle.solve(self, dt, 0 if braking else torque, brake_torque if braking else rolling_drag)

	var supported: bool = $Rear.load_force + $Front.load_force > 0
	$Thrusters.step(self, dt, boost, supported)
	if not ($Rear.touching or $Front.touching):
		$AirControl.step(self, steer)

func _process(_dt):
	var moving := linear_velocity.length_squared()>0.25 or absf(angular_velocity)>0.01 or absf($Front.wheel.omega)+absf($Rear.wheel.omega)>0.01 or debug
	if moving or was_moving:
		$Art.queue_redraw()
	was_moving = moving
