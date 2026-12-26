extends "res://scripts/environment/range.gd"

const Deck = preload("res://scripts/platforms/deck.gd")
const ZONES := ["DUST VALLEY","FOUNDRY","CLOUD SEA","STRATOSPHERE","ORBIT"]
# Centre, top, width. Four landings per biome.
const PADS := [
	Vector3(390,-195,420), Vector3(810,-410,380), Vector3(1220,-655,400), Vector3(805,-895,360),
	Vector3(390,-1150,350), Vector3(-35,-1410,390), Vector3(380,-1680,340), Vector3(800,-1960,350),
	Vector3(1220,-2250,350), Vector3(1640,-2500,320), Vector3(1220,-2770,330), Vector3(800,-3030,330),
	Vector3(370,-3320,380), Vector3(-90,-3650,390), Vector3(420,-4050,400), Vector3(970,-4560,420),
	Vector3(1590,-5210,480), Vector3(920,-5990,500), Vector3(180,-6880,510), Vector3(-620,-7900,570)
]
const GUST := Rect2(980,-2960,440,870)
var moving_decks := []
var zone := 0

func _enter_tree():
	super()
	if Session.adventure and Session.checkpoint:
		var pad: Vector3 = PADS[Session.checkpoint-1]
		$Car.position = Vector2(pad.x,pad.y-40)

func _build_track():
	course = "ORBIT"
	$HUD/Bar.add_theme_color_override("font_color",Color("19181a"))
	$HUD/Controls.add_theme_color_override("font_color",Color("19181a"))
	var hint := preload("res://scripts/ui/route_hint.gd").new()
	hint.world = self
	if Session.adventure:
		hint.next = Session.checkpoint
	$HUD.add_child(hint)
	summit = PADS[-1]
	road([-1850,-700,-1850,-210,-1450,-210,-1050,-40,-840,-125,-530,0,1440,0,1800,-160,2250,-160,2250,-700],1.1,"fffbec")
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
	if kind not in ["fixed","ice"]:
		moving_decks.append(deck)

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
	for deck in moving_decks:
		if absf(deck.position.y+altitude)<1500:
			deck.advance(dt,car)

func _process(dt):
	super(dt)
	if not get_tree().paused and not car.debug:
		var line := "  %s     /     %.2f g     R  Retry     F3  Data" % [ZONES[zone],car.gravity_scale]
		if Session.adventure:
			line += "   Adventure   /   CP %02d" % Session.checkpoint
		else:
			line += "   Classic"
		if Session.save_failed:
			line = "   Save failed"
		if GUST.has_point(car.position):
			line += "      WIND  ↗"
		if $HUD/Bar.text!=line:
			$HUD/Bar.text = line

func _draw_signs():
	if get_meta("detail",true):
		_landmarks()
	draw_string(ThemeDB.fallback_font,Vector2(-180,104),"INFINITE MAZE STUDIOS",HORIZONTAL_ALIGNMENT_CENTER,360,21,Color("bdbbb6"))
	for x in [-195,195]:
		draw_line(Vector2(x,95),Vector2(x*1.6,93),Color("a7a6a3"),1.6,true)
	draw_string(ThemeDB.fallback_font,Vector2(-140,42),"START     /     01   >>>",0,-1,20,Color.WHITE)
	draw_rect(GUST,Color(0.25,0.24,0.22,0.10))
	for x in range(1000,1400,85):
		for y in range(-2900,-2100,95):
			var end := Vector2(x+28,y-40)
			draw_line(Vector2(x,y),end,Color("656364"),2)
			draw_polyline([end+Vector2(-10,4),end,end+Vector2(1,11)],Color("656364"),2)

func _landmarks():
	var pen = preload("res://scripts/art/ink.gd")
	# Pen-and-ink road signs behind the launch line.
	for x in [-480,310,700,1060]:
		var base := Vector2(x,0)
		var top := base+Vector2(3,-105-abs(x)%90)
		pen.stroke(self,base,top,Color("535252"),5)
		pen.stroke(self,top+Vector2(-19,13),top+Vector2(21,11),Color("535252"),4)
		for side in [-1,1]:
			draw_circle(top+Vector2(side*14,7),4,Color("535252"))
		if x!=1060:
			var finish := 310 if x<0 else (700 if x==310 else 1060)
			var to := Vector2(finish+3,-105-abs(finish)%90)
			var wire := PackedVector2Array()
			for j in 41:
				var t := j/40.0
				wire.append(top.lerp(to,t)+Vector2(0,6+sin(t*PI)*46))
			draw_polyline(wire,Color("75736f"),1.4,true)
	var steel := Color("787777")
	for x in [-180,610,1450]:
		var foot := Vector2(x,-1070)
		draw_rect(Rect2(foot-Vector2(95,280),Vector2(190,280)),Color("b2afaa"))
		for i in 6:
			draw_line(foot+Vector2(-78,-30-i*40),foot+Vector2(78,-30-i*40),steel,13)
		draw_line(foot,foot+Vector2.UP*690,steel,19)
		draw_line(foot+Vector2(-90,-625),foot+Vector2(365,-625),steel,16)
		draw_polyline([foot+Vector2(-85,-625),foot+Vector2.UP*690,foot+Vector2(335,-625)],steel,4)
		draw_line(foot+Vector2(300,-625),foot+Vector2(300,-455),steel,3)
		draw_arc(foot+Vector2(300,-445),10,-PI/2,PI,16,steel,4,true)
		for i in 10:
			pen.stroke(self,foot+Vector2(-68+40*i,-619),foot+Vector2(-43+40*i,-633),Color("c0bfba"),2)
		for i in 8:
			pen.hatch(self,foot+Vector2(-6,-600+i*55),3,Color("dad8d1"))
		draw_line(foot+Vector2(-175,-120),foot+Vector2(430,-120),Color("999999"),42)
	for x in [0,810,1700]:
		var hub := Vector2(x,-2700)
		draw_line(hub,hub+Vector2.DOWN*350,Color("858688"),15)
		for blade in 3:
			draw_line(hub,hub+Vector2.UP.rotated(blade*TAU/3+0.4)*142,Color("919191"),13,true)
		draw_circle(hub,17,steel)
		var balloon := hub+Vector2(240,-295)
		draw_rect(Rect2(balloon+Vector2(-18,65),Vector2(36,25)),steel)
		draw_circle(balloon,62,Color("f5f4ea"))
		draw_arc(balloon,44,0,TAU,48,Color("979792"),16)
	for i in 11:
		var p := Vector2(-760+i*743%2500,-3700-i*430)
		draw_set_transform(p,sin(i)*0.58)
		draw_rect(Rect2(-23,-36,46,72),Color("b8b8b7"))
		for side in [-1,1]:
			for panel in 4:
				draw_rect(Rect2(side*(42+panel*29)-13,-27,26,54),Color("737378"))
		draw_arc(Vector2(0,-65),32,0,PI,24,Color("e2e1dd"),7)
	draw_set_transform(Vector2.ZERO)
