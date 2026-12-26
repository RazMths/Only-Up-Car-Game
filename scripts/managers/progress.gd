extends Node

signal finished(seconds: float, personal_best: bool)

const Save = preload("res://scripts/managers/save_manager.gd")
const REST_Y := -40.0
const PX_PER_METRE := 100.0
var records := Save.new()
var vehicle: RigidBody2D
var goal := Vector3.ZERO
var height := 0.0
var best := 0.0
var fastest := 0.0
var elapsed := 0.0
var started := false
var complete := false
var settled := 0.0
var save_delay := 0.0

func begin(car: RigidBody2D, course: String, summit: Vector3):
	vehicle = car
	goal = summit
	records.open(course)
	best = records.read("height")
	fastest = records.read("time")

func _physics_process(dt):
	if not is_instance_valid(vehicle):
		return
	if not started:
		started = absf(vehicle.throttle)>0 or vehicle.boost or absf(vehicle.linear_velocity.x)>10
		return
	height = maxf(0, (REST_Y-vehicle.position.y)/PX_PER_METRE)
	if height > best:
		best = height
		records.record("height", best)
	save_delay += dt
	if save_delay >= 1.0:
		records.flush()
		save_delay = 0
	if complete:
		return
	elapsed += dt
	if goal.z <= 0:
		return
	var landed := absf(vehicle.position.x-goal.x) < goal.z/2
	landed = landed and absf(vehicle.position.y-goal.y-REST_Y) < 10
	landed = landed and vehicle.get_node("Thrusters").grounded and vehicle.linear_velocity.length()<20
	landed = landed and cos(vehicle.rotation)>0.95
	settled = settled + dt if landed else 0.0
	if settled >= 0.35:
		complete = true
		var improved := fastest == 0 or elapsed < fastest
		if improved:
			fastest = elapsed
			records.record("time", fastest)
		records.flush()
		finished.emit(elapsed, improved)

func _exit_tree():
	records.flush()
