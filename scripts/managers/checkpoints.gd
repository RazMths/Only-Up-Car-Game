extends Node

const Session = preload("res://scripts/managers/session.gd")
var world
var candidate := 0
var stable := 0.0
var since_save := 0.0
var finished := false

func _ready():
	process_mode = PROCESS_MODE_PAUSABLE
	world = get_parent()
	world.get_node("Progress").finished.connect(_on_finish)

func _on_finish(_elapsed, _record):
	finished = true
	Session.reset_run()

func _physics_process(dt):
	if finished or not is_instance_valid(world.car):
		return
	var car: RigidBody2D = world.car
	var progress = world.get_node("Progress")
	var landing := 0
	if car.get_node("Thrusters").grounded and car.linear_velocity.length()<20 and cos(car.rotation)>0.95:
		for number in Session.CHECKPOINTS:
			if number<=Session.checkpoint:
				continue
			var pad: Vector3 = world.PADS[number-1]
			if absf(car.position.x-pad.x)<pad.z/2 and absf(car.position.y+40-pad.y)<10:
				landing = number
	if candidate!=landing:
		candidate = landing
		stable = 0
	stable += dt
	if landing and stable>=0.35:
		Session.checkpoint = landing
		Session.seconds = progress.elapsed
		Session.save()
	if Session.checkpoint and progress.started:
		Session.seconds = progress.elapsed
		since_save += dt
		if since_save>=5:
			Session.save()
			since_save = 0

func _exit_tree():
	if not finished and Session.checkpoint:
		Session.save()
