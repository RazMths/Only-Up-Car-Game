extends Node2D

const Surface = preload("res://scripts/physics/surface.gd")
var roads := []
var car

const bindings = {
	"boost":[KEY_SPACE, JOY_BUTTON_X],
	"pitch_left":[KEY_Q, JOY_BUTTON_LEFT_SHOULDER],
	"pitch_right":[KEY_E, JOY_BUTTON_RIGHT_SHOULDER],
	"forward":[KEY_D,KEY_RIGHT,JOY_BUTTON_DPAD_RIGHT],"reverse":[KEY_A,KEY_LEFT,JOY_BUTTON_DPAD_LEFT],"brake":[KEY_S,KEY_DOWN,JOY_BUTTON_A],"reset":[KEY_R,JOY_BUTTON_Y],"debug":[KEY_F3,JOY_BUTTON_BACK],"pause":[KEY_ESCAPE,JOY_BUTTON_START]}

func _ready():
	for action in bindings:
		if InputMap.has_action(action):
			continue
		InputMap.add_action(action)
		for code in bindings[action]:
			if code < 32:
				var button := InputEventJoypadButton.new()
				button.button_index = code
				InputMap.action_add_event(action,button)
			else:
				var key := InputEventKey.new()
				key.physical_keycode = code
				InputMap.action_add_event(action,key)
	_build_track()
	car = $Car
	$Car/Thrusters.energy_changed.connect(_show_energy)

func _show_energy(fraction: float):
	$HUD/Fuel.value = fraction * 100

func _build_track():
	road([-1700,-400,-1700,0,900,0,1400,-90,1650,-90,2000,-260,2350,-260,2850,0,3100,0,3150,-18,3200,0,3450,0,3540,-58,3580,-58,3670,0,4100,0])
	road([4100,0,5500,0],0.12,"86edff")
	road([5500,0,6350,0],1.55,"80efbc")
	road([6350,0,6600,-85])
	road([6700,0,7350,0,7570,-95])
	road([7760,65,8700,65,8700,-400])
	road([6100,480,8900,480])

func road(coords: Array, grip := 1.1, color := "ffca69"):
	var path := PackedVector2Array()
	for i in range(0,coords.size(),2):
		path.append(Vector2(coords[i],coords[i+1]))
	var surface := Surface.new()
	surface.grip = grip
	surface.tint = Color(color)
	var ground := StaticBody2D.new()
	ground.set_meta("surface",surface)
	add_child(ground)
	# Connected two-sided edges keep the road free of internal vertical seams.
	for i in range(path.size()-1):
		var edge := CollisionShape2D.new()
		var segment := SegmentShape2D.new()
		segment.a = path[i]
		segment.b = path[i+1]
		edge.shape = segment
		ground.add_child(edge)
	roads.append([path,surface])

func _unhandled_input(event):
	if event.is_action_pressed("pause"):
		get_tree().paused = not get_tree().paused
	if event.is_action_pressed("reset"):
		get_tree().paused = false
		get_tree().reload_current_scene()
	if event.is_action_pressed("debug"):
		car.debug = not car.debug

func _process(_dt):
	var label := "  R O A D   /   T O   O R B I T      •      02    TEST RANGE        D / A   DRIVE      S   BRAKE      R   RESET      F3   DATA  "
	if car.debug:
		label = "  %.1f km/h     REAR %.0f N     FRONT %.0f N     + COM     | suspension" % [car.linear_velocity.length()*0.036,car.get_node("Rear").load_force/100,car.get_node("Front").load_force/100]
	$HUD/Bar.text = "   PAUSED    /    ESC" if get_tree().paused else label

func _draw():
	for i in range(-12,48):
		var x := i*210
		var peak := -210 - 120*sin(i*3.45)
		draw_colored_polygon([Vector2(x-390,500),Vector2(x,peak),Vector2(x+440,500)],Color("79bac8"))
		draw_colored_polygon([Vector2(x,peak),Vector2(x+440,500),Vector2(x+210,500)],Color("68aabb"))
	for entry in roads:
		var path: PackedVector2Array = entry[0]
		var fill := path.duplicate()
		if fill[0].x == fill[1].x:
			fill.remove_at(0)
		if fill[-1].x == fill[-2].x:
			fill.remove_at(fill.size()-1)
		fill.append(Vector2(fill[-1].x,1050))
		fill.append(Vector2(fill[0].x,1050))
		draw_colored_polygon(fill,Color("233747"))
		draw_polyline(path,Color("122636"),22,true)
		draw_polyline(path,entry[1].tint,6,true)
	for item in [[-240,0,"01   RUNWAY"],[900,0,"10°"],[1650,-90,"26°"],[3000,0,"BUMP"],[4100,0,"ICE"],[5500,0,"GRIP"],[6350,0,"GAP  1"],[7350,0,"GAP  2"]]:
		var p := Vector2(item[0],item[1])
		draw_line(p,p+Vector2.UP*114,Color("264357"),5)
		draw_rect(Rect2(p+Vector2(-6,-129),Vector2(145,36)),Color("183348"))
		draw_string(ThemeDB.fallback_font,p+Vector2(4,-104),item[2],0,-1,17)
