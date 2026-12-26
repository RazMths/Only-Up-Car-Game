extends SceneTree

var failures := 0

func _initialize():
	run.call_deferred()

func check(ok, label):
	print("PASS " if ok else "FAIL ",label)
	if not ok:
		failures += 1

func run():
	for mode in ["lift","slide","pivot","rocker","break","rubber","ice"]:
		var deck = preload("res://scripts/platforms/deck.gd").new()
		deck.setup(Vector3(0,0,350),1,0,1,mode)
		root.add_child(deck)
		var car = preload("res://scenes/player/car.tscn").instantiate()
		car.automated = true
		car.braking = true
		car.position = Vector2(55,-40)
		root.add_child(car)
		var peak := 0.0
		var opened := false
		for i in (510 if mode=="break" else 120):
			await physics_frame
			deck.advance(1.0/120,car)
			peak = maxf(peak,-car.position.y)
			opened = opened or deck.collision_layer==0
		match mode:
			"lift": check(deck.position.y>90 and absf(car.position.y-deck.position.y+40)<10,mode)
			"slide": check(car.position.x>100,mode)
			"pivot": check(deck.rotation>0.2,mode)
			"rocker": check(deck.rotation>0.05,mode)
			"break": check(opened and deck.visible and deck.collision_layer==4 and car.position.y>150,mode)
			"rubber": check(peak>150,mode)
			"ice": check(deck.get_meta("surface").grip<0.2,mode)
		car.free()
		deck.free()
	quit(int(failures>0))
