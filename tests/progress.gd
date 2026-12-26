extends SceneTree

const Scene = preload("res://scenes/levels/playground.tscn")
const Save = preload("res://scripts/managers/save_manager.gd")
var failures := 0
var path := "user://qa-%d.cfg" % OS.get_process_id()

func _initialize():
	run.call_deferred()

func check(ok, label):
	print("PASS " if ok else "FAIL ",label)
	if not ok:
		failures += 1

func ticks(count):
	for i in count:
		await physics_frame

func mount():
	var scene = Scene.instantiate()
	scene.get_node("Progress").records.path = path
	root.add_child(scene)
	current_scene = scene
	return scene

func run():
	var stage = mount()
	var state = stage.get_node("Progress")
	await ticks(120)
	check(state.elapsed==0 and state.height==0,"stationary start")
	Input.action_press("boost")
	await ticks(40)
	Input.action_release("boost")
	check(state.height>0.45 and state.elapsed>0,"launch")
	paused = true
	var before: float = state.elapsed
	await ticks(60)
	check(state.elapsed==before,"pause freezes timer")
	paused = false
	await ticks(360)
	var peak: float = state.best
	check(peak>1 and state.height<0.02 and not state.complete,"peak retained after landing")
	stage.free()
	stage = mount()
	state = stage.get_node("Progress")
	check(is_equal_approx(state.best,peak) and state.elapsed==0,"fresh attempt restores peak")
	var records := Save.new()
	records.path = path
	records.open("RUNWAY")
	check(records.read("height")==0,"independent course")
	# Ground at the start becomes a test finish, using actual wheel contact.
	state.goal = Vector3(0,0,300)
	state.started = true
	await ticks(25)
	check(not state.complete,"brief contact rejected")
	await ticks(100)
	check(state.complete and state.fastest>0,"stable finish")
	var pb: float = state.fastest
	stage.free()
	stage = mount()
	state = stage.get_node("Progress")
	check(is_equal_approx(state.fastest,pb),"time persisted")
	state.started = true
	await ticks(180)
	state.goal = Vector3(0,0,300)
	await ticks(100)
	check(state.complete and state.elapsed>pb and is_equal_approx(state.fastest,pb),"slower finish keeps PB")
	stage.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	quit(int(failures>0))
