extends RefCounted

const RADIUS := 20.0
var omega := 0.0
var angle := 0.0

func step(dt: float, speed: float, drive: float, brake: float, inertia: float, limit: float) -> float:
	omega += drive * dt / inertia
	omega = move_toward(omega, 0, brake * dt / inertia)
	# Match tread velocity without exceeding the available friction impulse.
	var force := clampf((omega * RADIUS - speed) * inertia / (dt * RADIUS * RADIUS), -limit, limit)
	omega -= force * RADIUS * dt / inertia
	angle = wrapf(angle + omega * dt, -PI, PI)
	return force
