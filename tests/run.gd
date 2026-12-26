extends SceneTree

var car
var failures := 0

func _initialize():
	run.call_deferred()

func check(label, ok, data):
	print("PASS " if ok else "FAIL ",label," ",data)
	if not ok:
		failures += 1

func ticks(count):
	for i in count:
		await physics_frame

func spawn(x, y=-41, angle=0.0, speed=0.0):
	if car:
		car.free()
	car = preload("res://scenes/player/car.tscn").instantiate()
	car.position = Vector2(x,y)
	car.rotation = angle
	car.linear_velocity.x = speed
	car.automated = true
	root.add_child(car)
	await ticks(2)

func run():
	var track = preload("res://scenes/levels/range.tscn").instantiate()
	track.get_node("Progress").records.path = ""
	root.add_child(track)
	track.set_process(false)
	track.get_node("Camera").set_process(false)
	car = track.car
	await spawn(0)
	await ticks(240)
	var rest = car.position.y
	var jitter := 0.0
	for i in 240:
		await physics_frame
		jitter = maxf(jitter,absf(car.position.y-rest))
	check("settling",jitter<0.25 and absf(rest+40)<2,[rest,jitter])
	car.throttle = 1
	await ticks(120)
	check("drive",car.linear_velocity.x>300,car.linear_velocity)
	car.braking = true
	await ticks(120)
	check("stop",car.linear_velocity.length()<4,car.linear_velocity)
	await ticks(120)
	check("held brake",car.linear_velocity.length()<0.25,car.linear_velocity)
	car.braking = false
	car.throttle = -1
	await ticks(120)
	check("reverse",car.linear_velocity.x < -250,car.linear_velocity)
	await spawn(0)
	car.throttle = 1
	var summit := false
	var stable := true
	for i in 1200:
		await physics_frame
		if car.position.y < -285 and car.position.x > 2000:
			summit = true
		for axle in [car.get_node("Rear"),car.get_node("Front")]:
			stable = stable and axle.travel>=0 and axle.travel<=car.extension and is_finite(axle.wheel.omega)
		if car.position.x>3900:
			break
	check("grades",summit,car.position)
	check("bumps",car.position.x>3900 and absf(car.rotation)<0.5 and absf(car.position.y+40)<12,car.position)
	check("wheel bounds",stable,car.rotation)
	await ticks(780)
	check("gaps",car.position.x>7800 and absf(car.position.y-25)<15 and cos(car.rotation)>0.8,car.position)
	await spawn(0,-550)
	await ticks(480)
	check("drop",absf(car.position.y-rest)<2 and car.linear_velocity.length()<3,car.position)
	await spawn(0,-450)
	car.apply_torque_impulse(108000)
	await ticks(360)
	check("roof",cos(car.rotation)<-0.8 and absf(car.position.y+34)<4,car.position)
	for speed in [220,840]:
		await spawn(8380,25,0,speed)
		await ticks(240)
		check("wall %d"%speed,car.position.x<8650 and car.position.x>8500 and absf(car.linear_velocity.x)<speed, [car.position,car.linear_velocity])
	var distances := []
	for x in [0,4200]:
		await spawn(x,-40,0,420)
		car.braking = true
		await ticks(500)
		distances.append(car.position.x-x)
	check("ice",distances[1]>distances[0]*3,distances)
	quit(int(failures>0))
