extends SceneTree

func verify(ok, label):
	print("PASS " if ok else "FAIL ",label)
	if not ok:
		failures += 1

var failures := 0

func _initialize():
	run.call_deferred()

func ticks(count):
	for i in count:
		await physics_frame

func run():
	var track = preload("res://scenes/levels/orbit.tscn").instantiate()
	track.get_node("Progress").records.path = ""
	root.add_child(track)
	var car = track.get_node("Car")
	car.automated = true
	await ticks(120)
	for pad in track.PADS:
		var space: bool = pad.y <= -5210
		var direction := signf(pad.x-car.position.x)
		car.throttle = direction
		await ticks(47 if not space else 55)
		car.throttle = 0
		await ticks(10)
		# Test driver uses throttle and pitch, never assigns velocity or position.
		car.boost = true
		for j in 60:
			var t := clampf((pad.x-car.position.x-car.linear_velocity.x*((3.35 if space else 1.40)-j/120.0))*(0.00045 if space else 0.0017),-0.28,0.28)
			car.steer = clampf(20*(t-car.rotation)-2*car.angular_velocity,-1,1)
			await physics_frame
		car.steer = 0
		car.boost = false
		car.braking = true
		await ticks(610 if space else 390)
		verify(absf(car.position.y-pad.y+40)<8 and car.get_node("Thrusters").grounded,"pad %s" % car.position)
		if absf(car.position.y-pad.y+40)>8:
			quit(1)
			return
		car.braking = false
	var progress = track.get_node("Progress")
	verify(progress.complete and progress.fastest>0,"summit finish")
	quit(int(failures>0))
