extends SceneTree

var widest := 1.0
var max_fraction := 0.0
var peak_shake := 0.0
var ahead := false
var below := false

func observe(camera, car):
	widest = minf(widest,camera.zoom.x)
	var delta: Vector2 = (camera.position-car.position)*camera.zoom
	var fraction := delta.abs()/root.get_visible_rect().size
	max_fraction = maxf(max_fraction,maxf(fraction.x,fraction.y))
	peak_shake = maxf(peak_shake,camera.offset.length())
	ahead = ahead or delta.x>15
	below = below or delta.y>0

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
	var track = preload("res://scenes/levels/playground.tscn").instantiate()
	track.get_node("Progress").records.path = ""
	root.add_child(track)
	var car = track.get_node("Car")
	var camera = track.get_node("Camera")
	process_frame.connect(observe.bind(camera,car))
	car.automated = true
	await ticks(120)
	for pad in track.PADS:
		var direction := signf(pad.x-car.position.x)
		car.throttle = direction
		await ticks(47)
		car.throttle = 0
		await ticks(10)
		# Test driver uses throttle and pitch, never assigns velocity or position.
		car.boost = true
		for j in 60:
			var t := clampf((pad.x-car.position.x-car.linear_velocity.x*(1.40-j/120.0))*0.0017,-0.28,0.28)
			car.steer = clampf(20*(t-car.rotation)-2*car.angular_velocity,-1,1)
			await physics_frame
		car.steer = 0
		car.boost = false
		car.braking = true
		await ticks(230)
		verify(absf(car.position.y-pad.y+40)<3 and car.get_node("Thrusters").grounded,"pad %s" % car.position)
		if absf(car.position.y-pad.y+40)>3:
			quit(1)
			return
		car.braking = false
	var progress = track.get_node("Progress")
	verify(progress.complete and progress.fastest>0,"summit finish")
	var finish_time: float = progress.elapsed
	var peak: float = progress.best
	verify(widest<0.85 and camera.zoom.x>0.98,"flight zoom and recovery")
	verify(ahead,"horizontal lead")
	car.throttle = -1
	await ticks(100)
	car.throttle = 0
	car.braking = true
	for frame in 480:
		car.steer = clampf(-20*car.rotation-2*car.angular_velocity,-1,1)
		await physics_frame
	print("fall ",car.position," rotation ",car.rotation," shake ",peak_shake)
	verify(car.position.y>-2200 and car.position.y<-100 and car.get_node("Thrusters").grounded and car.linear_velocity.length()<5,"lower landing")
	verify(progress.elapsed==finish_time and progress.best==peak and progress.height<peak,"fall retains record and finish time")
	verify(max_fraction<0.38,"camera bounds")
	verify(below,"downward lead")
	verify(peak_shake>0,"impact feedback")
	camera.toggle_shake()
	verify(not camera.shake_enabled and camera.offset==Vector2.ZERO,"disable shake")
	quit(int(failures>0))
