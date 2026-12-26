extends SceneTree

var failed := 0
var impacts := 0
var peak := 0.0
var recorded := PackedVector2Array()
var capture := AudioEffectCapture.new()

func check(ok, label):
	print("PASS " if ok else "FAIL ",label)
	if not ok:
		failed += 1

func ticks(count):
	for i in count:
		await physics_frame
		if capture.can_get_buffer(256):
			for frame in capture.get_buffer(capture.get_frames_available()):
				recorded.append(frame)
				peak = maxf(peak,absf(frame.x))

func _initialize():
	run.call_deferred()

func run():
	var stage = preload("res://scenes/levels/orbit.tscn").instantiate()
	stage.get_node("Progress").records.path = ""
	root.add_child(stage)
	var car = stage.get_node("Car")
	var sound = car.get_node("VehicleSound")
	var fx = car.get_node("RoadFX")
	fx.impact.connect(func(_power): impacts+=1)
	car.automated = true
	AudioServer.add_bus_effect(0,capture)
	await ticks(100)
	check(impacts==0,"rest is quiet apart from idle")
	for name in ["Motor","Jets","Wind","Impact"]:
		check(sound.channels[name].stream.get_length()>0.3 and AudioServer.get_bus_index(name)>0,name)
	car.throttle = 1
	await ticks(65)
	check(sound.rpm>0.15 and fx.cursor>0,"rev and tread dust")
	car.throttle = 0
	car.braking = true
	await ticks(16)
	check(fx.pool.any(func(p): return p.left>0 and p.kind==2),"braking marks")
	car.boost = true
	await ticks(38)
	check(sound.channels.Jets.volume_db>-10,"thrust mix")
	car.boost = false
	await ticks(285)
	check(impacts>0,"landing feedback")
	check(fx.pool.size()==96,"bounded pool")
	check(sound.channels.Jets.volume_db < -60,"jet cutoff")
	if sound.audible:
		print("mix peak ",peak)
		check(peak>0.001 and peak<1,"audio mix")
	if "--sample" in OS.get_cmdline_user_args():
		var bytes := PackedByteArray()
		bytes.resize(recorded.size()*2)
		for i in recorded.size():
			bytes.encode_s16(i*2,roundi(clampf(recorded[i].x,-1,1)*32767))
		var clip := AudioStreamWAV.new()
		clip.format = AudioStreamWAV.FORMAT_16_BITS
		clip.mix_rate = int(AudioServer.get_mix_rate())
		clip.data = bytes
		clip.save_to_wav("user://preview.wav")
	AudioServer.remove_bus_effect(0,AudioServer.get_bus_effect_count(0)-1)
	stage.queue_free()
	await create_timer(0.25,true,false,true).timeout
	quit(int(failed>0))
