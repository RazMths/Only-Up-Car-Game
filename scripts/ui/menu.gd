extends Control

const Session = preload("res://scripts/managers/session.gd")
const Pen = preload("res://scripts/art/ink.gd")
const RED := Color("b51d40")
var panel := VBoxContainer.new()
var page := "home"
var hint := Label.new()
var paper := Control.new()

func _ready():
	Session.load_profile()
	add_child(paper)
	paper.draw.connect(draw_paper)
	resized.connect(layout)
	var car = preload("res://scenes/player/car.tscn").instantiate()
	car.freeze = true
	car.process_mode = PROCESS_MODE_DISABLED
	car.scale = Vector2.ONE*2.5
	car.position = Vector2(802,350)
	car.rotation = -0.19
	paper.add_child(car)
	paper.add_child(panel)
	panel.position = Vector2(82,286)
	panel.custom_minimum_size.x = 356
	panel.add_theme_constant_override("separation",8)
	paper.add_child(hint)
	hint.position = Vector2(82,527)
	hint.add_theme_color_override("font_color",Pen.BLACK)
	hint.add_theme_font_size_override("font_size",16)
	layout()
	show_page("home")

func layout():
	paper.scale = Vector2.ONE*minf(size.x/1152,size.y/648)
	paper.position = (size-Vector2(1152,648)*paper.scale)/2
	paper.queue_redraw()

func draw_paper():
	var font := ThemeDB.fallback_font
	paper.draw_rect(Rect2(-4000,-4000,8000,8000),Color("f8f6ec"))
	paper.draw_circle(Vector2(890,237),133,RED,true,-1,true)
	for i in 26:
		var n := Vector2.from_angle(TAU*i/26)
		paper.draw_line(Vector2(890,237)+n*144,Vector2(890,237)+n*(150+5*(i%3)),Pen.BLACK,1.5,true)
	paper.draw_colored_polygon([Vector2(450,562),Vector2(635,271),Vector2(713,358),Vector2(988,193),Vector2(1240,427),Vector2(1240,648),Vector2(450,648)],Color("d5d2ca"))
	Pen.hatch(paper,Vector2(610,343),9)
	var a := Vector2(470,535)
	var b := Vector2(1190,397)
	paper.draw_colored_polygon([a,b,Vector2(1190,680),Vector2(470,680)],Pen.BLACK)
	Pen.stroke(paper,a,b,Pen.BLACK,7)
	for i in 65:
		var p := a.lerp(b,i/65.0)+Vector2.DOWN*10
		paper.draw_line(p,p+Vector2(-9,14+i%6),Color("777474"),1.5)
	# Spiral proportions follow the supplied studio mark.
	paper.draw_set_transform(Vector2(81,46),0,Vector2.ONE*0.025)
	paper.draw_polyline([Vector2(741,818),Vector2(957,818),Vector2(957,1036),Vector2(528,1036),Vector2(528,602),Vector2(1197,602),Vector2(1197,1274),Vector2(288,1274),Vector2(288,367),Vector2(1435,367),Vector2(1435,1510),Vector2(50,1510),Vector2(50,128),Vector2(1435,128)],RED,52,true)
	paper.draw_circle(Vector2(741,818),69,RED,true,-1,true)
	paper.draw_colored_polygon([Vector2(1406,27),Vector2(1573,126),Vector2(1406,226)],RED)
	paper.draw_set_transform(Vector2.ZERO)
	paper.draw_string(font,Vector2(135,72),"I N F I N I T E   M A Z E   S T U D I O S",0,-1,16,Pen.BLACK)
	paper.draw_string(font,Vector2(77,153),"ROAD TO",0,-1,60,Pen.BLACK)
	paper.draw_string(font,Vector2(73,244),"ORBIT",0,-1,102,RED)
	Pen.stroke(paper,Vector2(83,260),Vector2(438,260),Pen.BLACK,3)
	paper.draw_string(font,Vector2(82,611),"07    /    ROAD TO ORBIT",0,-1,14,Pen.BLACK)

func option(title: String, action: Callable):
	var btn := Button.new()
	btn.text = title
	btn.custom_minimum_size.y = 47
	btn.add_theme_font_size_override("font_size",20)
	for state in ["normal","hover","pressed","focus"]:
		var box := StyleBoxFlat.new()
		box.bg_color = Pen.BLACK if state=="normal" else RED
		btn.add_theme_stylebox_override(state,box)
	btn.pressed.connect(action)
	panel.add_child(btn)
	if panel.get_child_count()==1:
		btn.grab_focus()
	return btn

func show_page(key: String):
	page = key
	for child in panel.get_children():
		panel.remove_child(child)
		child.queue_free()
	panel.size = Vector2.ZERO
	hint.text = ""
	match key:
		"home":
			if Session.checkpoint:
				option("Continue   /   Pad %02d" % Session.checkpoint,start.bind(true,false))
			option("Play",show_page.bind("mode"))
			option("Settings",show_page.bind("settings"))
			option("Exit",get_tree().quit)
		"mode":
			option("Classic",start.bind(false,false))
			option("Adventure",new_adventure)
			option("Back",show_page.bind("home"))
			hint.text = "Classic starts from the ground.\nAdventure saves at 04, 08, 12 and 16."
		"confirm":
			option("Keep save",show_page.bind("home"))
			option("Replace save",start.bind(true,true))
			hint.text = "Replace your Adventure checkpoint?"
		"settings":
			for setting in Session.prefs:
				option(setting_text(setting),toggle.bind(setting))
			option("Back",show_page.bind("home"))
			hint.text = ""

func setting_text(setting):
	return setting+"    /    "+("On" if Session.prefs[setting] else "Off")

func toggle(setting):
	Session.toggle(setting)
	panel.get_child(Session.prefs.keys().find(setting)).text = setting_text(setting)
	if Session.save_failed:
		hint.text = "Settings could not be saved."
		hint.position.y = 565

func new_adventure():
	if Session.checkpoint:
		show_page("confirm")
	else:
		start(true,true)

func start(adventure: bool, fresh: bool):
	Session.adventure = adventure
	if fresh:
		Session.reset_run()
	get_tree().change_scene_to_file.call_deferred(Session.WORLD)

func _unhandled_input(event):
	if event.is_action_pressed("ui_cancel") and page!="home":
		show_page("home")
