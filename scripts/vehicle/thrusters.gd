extends Node2D

signal energy_changed(fraction: float)

@export_range(0, 40000, 100) var force_per_jet := 14000.0
@export_range(0.05, 3, 0.01) var capacity_seconds := 0.48
@export_range(0, 4, 0.01) var recharge_per_second := 0.32
@export_range(0, 1, 0.01) var spool_seconds := 0.07
@export_range(0, 1, 0.01) var ignition_power := 0.65
var fuel: float
var power := 0.0
var burn_time := 0.0
var grounded := false

func _ready():
	fuel = capacity_seconds

func step(body: RigidBody2D, dt: float, requested: bool, supported: bool):
	grounded = supported
	var previous := fuel
	fuel = minf(fuel, capacity_seconds)
	if requested and fuel > 0:
		burn_time += dt
		var ramp := minf(1, burn_time / maxf(dt, spool_seconds))
		power = lerpf(ignition_power, 1, ramp) * minf(1, fuel / dt)
		fuel = maxf(0, fuel - dt)
		for nozzle in [$RearJet, $FrontJet]:
			var offset: Vector2 = nozzle.global_position - body.global_position
			body.apply_force(-body.global_transform.y * force_per_jet * power, offset)
	else:
		burn_time = 0
		power = 0
		if supported and not requested:
			fuel = minf(capacity_seconds, fuel + recharge_per_second * dt)
	if previous != fuel:
		energy_changed.emit(fuel / capacity_seconds)
