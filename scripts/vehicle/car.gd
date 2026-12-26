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
var automated := false
var throttle := 0.0
var braking := false

func _physics_process(dt):
	if not automated:
		throttle = Input.get_axis("reverse", "forward")
		braking = Input.is_action_pressed("brake")
	for axle in [$Rear, $Front]:
		var ratio: float = axle.wheel.omega * 20 * signf(throttle) / free_speed
		var torque := throttle * motor_torque * clampf(1 - ratio, 0, 1)
		axle.solve(self, dt, 0 if braking else torque, brake_torque if braking else rolling_drag)

func _process(_dt):
	$Art.queue_redraw()
