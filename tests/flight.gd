extends "res://tests/run.gd"

func jump(frames: int) -> float:
	await spawn(0)
	await ticks(120)
	car.boost = true
	await ticks(frames)
	car.boost = false
	var peak := 0.0
	for i in 150:
		peak = maxf(peak,-car.position.y-40)
		await physics_frame
	return peak

func run():
	var track = preload("res://scenes/levels/range.tscn").instantiate()
	track.get_node("Progress").records.path = ""
	root.add_child(track)
	track.set_process(false)
	track.get_node("Camera").set_process(false)
	car = track.car
	Input.action_press("pitch_right")
	await ticks(90)
	check("ground steering locked",absf(car.rotation)<0.03,car.rotation)
	Input.action_release("pitch_right")
	Input.action_press("boost")
	await ticks(24)
	Input.action_release("boost")
	check("input and gauge",car.position.y < -60 and track.get_node("HUD/Fuel").value < 70,car.position)
	var low := await jump(18)
	var high := await jump(65)
	check("variable height",low>15 and high>low*3,[low,high])
	await spawn(0,-500,0,250)
	car.boost = true
	await ticks(20)
	car.boost = false
	var jets = car.get_node("Thrusters")
	var saved: float = jets.fuel
	await ticks(60)
	check("momentum",absf(car.linear_velocity.x-250)<0.1 and absf(car.rotation)<0.01,car.linear_velocity)
	check("no air refill",jets.fuel==saved and saved>0,saved)
	var descent: float = car.linear_velocity.y
	car.boost = true
	await ticks(12)
	check("landing pulse",descent>0 and car.linear_velocity.y<descent and jets.fuel<saved,car.linear_velocity)
	await ticks(90)
	check("cutoff",jets.fuel==0 and jets.power==0 and car.linear_velocity.y>0,jets.fuel)
	await ticks(240)
	check("held empty",jets.grounded and jets.fuel==0,car.position)
	car.boost = false
	await ticks(60)
	check("recharge",jets.fuel>0 and jets.fuel<jets.capacity_seconds,jets.fuel)
	await ticks(180)
	check("full",jets.fuel==jets.capacity_seconds,jets.fuel)
	await spawn(0,-500,PI/6)
	car.boost = true
	await ticks(20)
	check("tilted thrust",car.linear_velocity.x>130 and car.linear_velocity.y<0,car.linear_velocity)
	await spawn(0,-500)
	car.get_node("Thrusters/FrontJet").position.x += 15
	car.boost = true
	await ticks(12)
	check("offset torque",car.angular_velocity < -0.2,car.angular_velocity)
	for direction in [-1,1]:
		await spawn(0,-500)
		car.steer = direction
		await ticks(30)
		check("pitch %d"%direction,car.angular_velocity*direction>1,car.angular_velocity)
		car.steer = -direction
		await ticks(30)
		check("counter steer",car.angular_velocity*direction<0,car.angular_velocity)
	quit(int(failures>0))
