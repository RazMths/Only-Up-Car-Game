extends SceneTree

const Session = preload("res://scripts/managers/session.gd")
var failures := 0

func _initialize():
	run.call_deferred()

func verify(ok, label):
	print("PASS " if ok else "FAIL ",label)
	if not ok:
		failures += 1

func ticks(count):
	for i in count:
		await physics_frame

func run():
	Session.path = "user://qa_session_%d.cfg" % OS.get_process_id()
	Session.load_profile()
	change_scene_to_file("res://studio/intro.tscn")
	await scene_changed
	await ticks(15)
	verify(current_scene.get_node("Film").is_playing(),"intro playing")
	current_scene.finish()
	await scene_changed
	verify(current_scene.panel.get_child(0).text=="Play","new profile")
	current_scene.show_page("settings")
	current_scene.toggle("Timer")
	current_scene.toggle("Camera shake")
	Session.loaded = false
	Session.prefs["Timer"] = true
	Session.load_profile()
	verify(not Session.prefs["Timer"] and not Session.prefs["Camera shake"],"persistent options")
	current_scene.new_adventure()
	await scene_changed
	var stage = current_scene
	var car = stage.get_node("Car")
	var state = stage.get_node("Progress")
	state.records.path = ""
	await ticks(90)
	state.started = true
	verify(state.records.course=="ADVENTURE","separate records")
	for number in Session.CHECKPOINTS:
		var pad = stage.PADS[number-1]
		# Fixture places the car above each landing before real suspension settles.
		PhysicsServer2D.body_set_state(car.get_rid(),PhysicsServer2D.BODY_STATE_TRANSFORM,Transform2D(0,Vector2(pad.x,pad.y-44)))
		await ticks(20)
		verify(Session.checkpoint<number,"brief contact %d"%number)
		await ticks(100)
		verify(Session.checkpoint==number,"stable checkpoint %d"%number)
	stage.pause_menu.toggle()
	var time: float = state.elapsed
	await ticks(45)
	verify(paused and state.elapsed==time,"paused")
	stage.pause_menu.leave(true)
	await scene_changed
	await ticks(15)
	verify(absf(current_scene.get_node("Car").position.y+4600)<10 and current_scene.get_node("Progress").elapsed>=time-0.02,"retry and timer")
	current_scene.pause_menu.leave(false)
	await scene_changed
	Session.checkpoint = 0
	Session.loaded = false
	Session.load_profile()
	verify(Session.checkpoint==16 and current_scene.panel.get_child(0).text.contains("Continue"),"continue on disk")
	current_scene.new_adventure()
	verify(current_scene.page=="confirm" and Session.checkpoint==16,"confirm replacement")
	current_scene.start(false,false)
	await scene_changed
	await ticks(20)
	verify(current_scene.get_node("Car").position.y>-60 and Session.checkpoint==16,"classic preserves adventure")
	current_scene.pause_menu.leave(false)
	await scene_changed
	current_scene.panel.get_child(0).pressed.emit()
	await scene_changed
	await ticks(15)
	verify(absf(current_scene.get_node("Car").position.y+4600)<10,"continue position")
	current_scene.get_node("Progress").finished.emit(100.0,true)
	verify(Session.checkpoint==0,"cleared on finish")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Session.path))
	quit(int(failures>0))
