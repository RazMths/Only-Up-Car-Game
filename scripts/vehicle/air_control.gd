extends Node

@export_range(0, 1000000, 1000) var torque := 280000.0
@export_range(0.1, 12, 0.1) var max_rate := 4.2

func step(body: RigidBody2D, axis: float):
	# Fade assist at high spin while retaining full counter-steering.
	var gain := clampf(1 - signf(axis) * body.angular_velocity / max_rate, 0, 1)
	body.apply_torque(axis * torque * gain)
