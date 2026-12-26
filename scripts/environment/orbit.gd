extends "res://scripts/environment/range.gd"

const Deck = preload("res://scripts/platforms/deck.gd")
const ZONES := ["DUST VALLEY","FOUNDRY","CLOUD SEA","STRATOSPHERE","ORBIT"]
# Centre, top, width. Four landings per biome.
const PADS := [
	Vector3(390,-195,420), Vector3(810,-410,380), Vector3(1220,-655,400), Vector3(805,-895,360),
	Vector3(390,-1150,350), Vector3(-35,-1410,390), Vector3(380,-1680,340), Vector3(800,-1960,350),
	Vector3(1220,-2250,350), Vector3(1640,-2500,320), Vector3(1220,-2770,330), Vector3(800,-3030,330),
	Vector3(370,-3320,380), Vector3(-90,-3650,390), Vector3(420,-4050,400), Vector3(970,-4560,420),
	Vector3(1590,-5210,440), Vector3(920,-5990,460), Vector3(180,-6880,470), Vector3(-620,-7900,570)
]
const GUST := Rect2(980,-2960,440,870)
var decks := []
var zone := 0

func _build_track():
	course = "ORBIT"
	var hint := preload("res://scripts/ui/route_hint.gd").new()
	hint.world = self
	$HUD.add_child(hint)
	summit = PADS[-1]
	road([-1850,-700,-1850,-210,-1450,-210,-1050,-40,-840,-125,-530,0,1440,0,1800,-160,2250,-160,2250,-700],1.1,"fbc178")
	for x in [-370,-295]:
		var crate := preload("res://scripts/environment/crate.gd").new()
		crate.position = Vector2(x,-32)
		add_child(crate)
	for i in PADS.size():
		var arrow := 0 if i == PADS.size()-1 else signi(int(PADS[i+1].x-PADS[i].x))
		add_deck(PADS[i],i/4,i+1,arrow,"fixed")
	# Optional routes and catch platforms.
	add_deck(Vector3(1600,-970,275),1,0,-1,"lift")
	add_deck(Vector3(1240,-1260,280),1,0,-1,"slide")
	add_deck(Vector3(830,-1530,250),1,0,-1,"pivot")
	add_deck(Vector3(-450,-1690,280),1,0,1,"rubber")
	add_deck(Vector3(-50,-2000,300),2,0,1,"ice")
	add_deck(Vector3(370,-2280,250),2,0,1,"break")
	add_deck(Vector3(790,-2540,250),2,0,1,"rocker")
	add_deck(Vector3(1650,-3150,300),3,0,-1,"ice")
	add_deck(Vector3(1100,-3730,320),3,0,-1,"pivot")
	add_deck(Vector3(150,-5030,380),4,0,1,"slide")

func add_deck(pad: Vector3, biome: int, number: int, arrow: int, kind: String):
	var deck := Deck.new()
	deck.setup(pad,biome,number,arrow,kind)
	add_child(deck)
	decks.append(deck)

func _physics_process(dt):
	if get_tree().paused or not is_instance_valid(car):
		return
	var altitude: float = -car.position.y
	car.gravity_scale = lerpf(1,0.42,smoothstep(3100,5700,altitude))
	if GUST.has_point(car.position) and not car.get_node("Thrusters").grounded:
		car.apply_central_force(Vector2(48,-70)*car.mass)
	zone = 0
	for i in [4,8,12,16]:
		if altitude > -PADS[i].y-140:
			zone += 1
	for deck in decks:
		if deck.kind != "fixed" and absf(deck.position.y+altitude)<1500:
			deck.advance(dt,car)

func _process(dt):
	super(dt)
	var ink := Color("142e45").lerp(Color.WHITE,smoothstep(3000,4100,-car.position.y))
	$HUD/Bar.add_theme_color_override("font_color",ink)
	$HUD/Controls.add_theme_color_override("font_color",ink)
	if not get_tree().paused and not car.debug:
		$HUD/Bar.text = "  %s     /     %.2f g     R  Retry     TAB  Practice" % [ZONES[zone],car.gravity_scale]
		if GUST.has_point(car.position):
			$HUD/Bar.text += "      WIND  ↗"

func _draw_signs():
	_landmarks()
	draw_string(ThemeDB.fallback_font,Vector2(-140,42),"LAUNCH    /    01   >>>",0,-1,20,Color.WHITE)
	draw_rect(GUST,Color(0.7,1,1,0.16))
	for x in range(1000,1400,85):
		for y in range(-2900,-2100,95):
			var end := Vector2(x+28,y-40)
			draw_line(Vector2(x,y),end,Color.WHITE,2)
			draw_polyline([end+Vector2(-10,4),end,end+Vector2(1,11)],Color.WHITE,2)

func _landmarks():
	var steel := Color("47798c")
	for x in [-180,610,1450]:
		var foot := Vector2(x,-1070)
		draw_rect(Rect2(foot-Vector2(95,280),Vector2(190,280)),Color("649bac"))
		for i in 6:
			draw_line(foot+Vector2(-78,-30-i*40),foot+Vector2(78,-30-i*40),steel,13)
		draw_line(foot,foot+Vector2.UP*690,steel,19)
		draw_line(foot+Vector2(-90,-625),foot+Vector2(365,-625),steel,16)
		draw_polyline([foot+Vector2(-85,-625),foot+Vector2.UP*690,foot+Vector2(335,-625)],steel,4)
		draw_line(foot+Vector2(300,-625),foot+Vector2(300,-455),steel,3)
		draw_line(foot+Vector2(-175,-120),foot+Vector2(430,-120),Color("5f8fa0"),42)
	for x in [0,810,1700]:
		var hub := Vector2(x,-2700)
		draw_line(hub,hub+Vector2.DOWN*350,Color("a4ced6"),15)
		for blade in 3:
			draw_line(hub,hub+Vector2.UP.rotated(blade*TAU/3+0.4)*142,Color("cfe5e6"),13,true)
		draw_circle(hub,17,steel)
		var balloon := hub+Vector2(240,-295)
		draw_rect(Rect2(balloon+Vector2(-18,65),Vector2(36,25)),steel)
		draw_circle(balloon,62,Color("eb9167"))
		draw_arc(balloon,44,0,TAU,48,Color("ffe1b1"),16)
	for i in 11:
		var p := Vector2(-760+i*743%2500,-3700-i*430)
		draw_set_transform(p,sin(i)*0.58)
		draw_rect(Rect2(-23,-36,46,72),Color("a9b4cb"))
		for side in [-1,1]:
			for panel in 4:
				draw_rect(Rect2(side*(42+panel*29)-13,-27,26,54),Color("425898"))
		draw_arc(Vector2(0,-65),32,0,PI,24,Color("bdcee2"),7)
	draw_set_transform(Vector2.ZERO)
