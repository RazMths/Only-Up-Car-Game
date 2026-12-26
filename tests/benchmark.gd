extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var session = preload("res://scripts/managers/session.gd")
	session.load_profile()
	session.prefs["Full detail"] = not "--low" in OS.get_cmdline_user_args()
	print("full_detail=",session.prefs["Full detail"])
	var stage = preload("res://scenes/levels/orbit.tscn").instantiate()
	stage.get_node("Progress").records.path = ""
	root.add_child(stage)
	var car = stage.get_node("Car")
	car.automated = true
	for i in 40:
		await process_frame
	var start := Time.get_ticks_usec()
	var max_nodes := 0
	for i in 240:
		car.boost = i%120<29
		car.throttle = 1 if i<32 else 0
		max_nodes = maxi(max_nodes,get_node_count())
		await process_frame
	var duration := (Time.get_ticks_usec()-start)/1e6
	print("frames=240  seconds=%.3f  fps=%.2f  max_nodes=%d" % [duration,240/duration,max_nodes])
	stage.queue_free()
	# Fixed simulation steps can run faster than the audio thread.
	var until := Time.get_ticks_msec()+500
	while Time.get_ticks_msec()<until:
		await process_frame
	quit()
