extends Node2D

const Surface = preload("res://scripts/physics/surface.gd")
const Session = preload("res://scripts/managers/session.gd")
var pause_menu: CanvasLayer
var summit := Vector3.ZERO
var course := "RUNWAY"
var roads := []
var car

const bindings = {
	"timer":[KEY_T, JOY_BUTTON_B],
	"switch_track":[KEY_TAB, JOY_BUTTON_RIGHT_STICK],
	"shake":[KEY_F4, JOY_BUTTON_LEFT_STICK],
	"boost":[KEY_SPACE, JOY_BUTTON_X],
	"pitch_left":[KEY_Q, JOY_BUTTON_LEFT_SHOULDER],
	"pitch_right":[KEY_E, JOY_BUTTON_RIGHT_SHOULDER],
	"forward":[KEY_D,KEY_RIGHT,JOY_BUTTON_DPAD_RIGHT],"reverse":[KEY_A,KEY_LEFT,JOY_BUTTON_DPAD_LEFT],"brake":[KEY_S,KEY_DOWN,JOY_BUTTON_A],"reset":[KEY_R,JOY_BUTTON_Y],"debug":[KEY_F3,JOY_BUTTON_BACK],"pause":[KEY_ESCAPE,JOY_BUTTON_START]}

func _enter_tree():
	Session.load_profile()
	set_meta("detail",Session.prefs["Full detail"])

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
	Session.load_profile()
	pause_menu = preload("res://scripts/ui/pause.gd").new()
	add_child(pause_menu)
	_build_track()
	$HUD/Controls.text = "SPACE  Jet     Q / E  Rotate     TAB  Tracks     T  Timer"
	car = $Car
	var sound := preload("res://scripts/audio/vehicle_sound.gd").new()
	sound.name = "VehicleSound"
	car.add_child(sound)
	var fx := preload("res://scripts/effects/road_fx.gd").new()
	fx.name = "RoadFX"
	fx.detailed = Session.prefs["Full detail"]
	car.add_child(fx)
	fx.impact.connect(sound.impact)
	if not fx.detailed:
		for nozzle in $Car/Thrusters.get_children():
			nozzle.smoke.amount = 5
			nozzle.dust.amount = 4
	var adventure := course=="ORBIT" and Session.adventure
	$Progress.begin(car, "ADVENTURE" if adventure else course, summit)
	if adventure:
		if Session.checkpoint:
			$Progress.elapsed = Session.seconds
			$Progress.height = maxf(0,(-40-car.position.y)/100)
		add_child(preload("res://scripts/managers/checkpoints.gd").new())
	$HUD/Footer/Telemetry.bind($Progress)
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
		pause_menu.toggle()
		return
	if get_tree().paused:
		return
	if event.is_action_pressed("timer"):
		Session.toggle("Timer")
	if event.is_action_pressed("shake"):
		Session.toggle("Camera shake")
		$Camera.shock = 0
		$Camera.offset = Vector2.ZERO
	if event.is_action_pressed("switch_track"):
		get_tree().paused = false
		var next: String = {"ORBIT":"range", "RUNWAY":"playground", "SWITCHBACK":"orbit"}[course]
		get_tree().change_scene_to_file.call_deferred("res://scenes/levels/%s.tscn" % next)
		return
	if event.is_action_pressed("reset"):
		get_tree().paused = false
		get_tree().reload_current_scene()
	if event.is_action_pressed("debug"):
		car.debug = not car.debug

func _process(_dt):
	if course=="ORBIT" and not car.debug and not get_tree().paused:
		return
	var label := "  ORBIT    /    08   %s       A D  Drive     S  Brake     R  Reset     F3  Data     F4  Shake %s" % [course, "ON" if $Camera.shake_enabled else "OFF"]
	if car.debug:
		label = "  %.1f km/h     REAR %.0f N     FRONT %.0f N     + COM    %d FPS" % [car.linear_velocity.length()*0.036,car.get_node("Rear").load_force/100,car.get_node("Front").load_force/100,Engine.get_frames_per_second()]
	$HUD/Bar.text = "   PAUSED    /    ESC" if get_tree().paused else label

func _draw():
	for entry in roads:
		var path: PackedVector2Array = entry[0]
		var fill := path.duplicate()
		if fill[0].x == fill[1].x:
			fill.remove_at(0)
		if fill[-1].x == fill[-2].x:
			fill.remove_at(fill.size()-1)
		fill.append(Vector2(fill[-1].x,1050))
		fill.append(Vector2(fill[0].x,1050))
		draw_colored_polygon(fill,Color("242326"))
		draw_polyline(path,Color("19181a"),22,true)
		draw_polyline(path,entry[1].tint,5,true)
		if not get_meta("detail",true):
			continue
		for j in range(path.size()-1):
			var start := path[j]
			var end := path[j+1]
			for k in range(0,int(end.x-start.x),10):
				var p := start.lerp(end,k/(end.x-start.x))+Vector2.DOWN*7
				draw_line(p,p+Vector2(-7,10+5*sin(k)),Color("777571"),1.3,true)
	_draw_signs()

func _draw_signs():
	for item in [[-240,0,"01   RUNWAY"],[900,0,"10°"],[1650,-90,"26°"],[3000,0,"BUMP"],[4100,0,"ICE"],[5500,0,"GRIP"],[6350,0,"GAP  1"],[7350,0,"GAP  2"]]:
		var p := Vector2(item[0],item[1])
		draw_line(p,p+Vector2.UP*114,Color("264357"),5)
		draw_rect(Rect2(p+Vector2(-6,-129),Vector2(145,36)),Color("183348"))
		draw_string(ThemeDB.fallback_font,p+Vector2(4,-104),item[2],0,-1,17)
