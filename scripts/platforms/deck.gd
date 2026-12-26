extends AnimatableBody2D

const Surface = preload("res://scripts/physics/surface.gd")
const Pen = preload("res://scripts/art/ink.gd")
const INK := Color("19181a")
var kind: String
var width: float
var zone: int
var serial: int
var direction: int
var home: Vector2
var clock := 0.0
var tilt_speed := 0.0
var collapse := 0.0

func setup(pad: Vector3, biome: int, number: int, arrow: int, mode: String):
	home = Vector2(pad.x,pad.y)
	position = home
	kind = mode
	width = pad.z
	zone = biome
	serial = number
	direction = arrow
	sync_to_physics = false
	collision_layer = 4
	var surface := Surface.new()
	surface.grip = 0.12 if kind == "ice" else 1.1
	set_meta("surface",surface)
	var shape := RectangleShape2D.new()
	shape.size = Vector2(width,26)
	var collider := CollisionShape2D.new()
	collider.shape = shape
	collider.position.y = 13
	collider.one_way_collision = true
	add_child(collider)

func advance(dt: float, car: RigidBody2D):
	clock += dt
	var local := to_local(car.global_position)
	var loaded: bool = absf(local.x)<width/2 and absf(local.y+40)<16 and car.get_node("Thrusters").grounded
	var last := position
	var angle := rotation
	match kind:
		"lift": position.y = home.y+sin(clock*1.4)*110
		"slide": position.x = home.x+sin(clock)*80
		"pivot": rotation = sin(clock*1.6)*0.28
		"rocker":
			var torque := local.x*car.mass*0.003 if loaded else 0.0
			tilt_speed += (torque-rotation*12-tilt_speed*3)*dt
			rotation = clampf(rotation+tilt_speed*dt,-0.45,0.45)
		"rubber":
			if loaded and clock>0.5:
				car.apply_central_impulse(Vector2.UP*car.mass*680)
				clock = 0
		"break":
			if loaded or collapse>0:
				collapse += dt
				if collapse>4:
					collapse = 0
				visible = collapse<1.2
				collision_layer = 4 if visible else 0
				queue_redraw()
	constant_linear_velocity = (position-last)/dt
	constant_angular_velocity = (rotation-angle)/dt

func _draw():
	var half := width/2
	var color: Color = Pen.PAPER
	if kind == "ice": color = Color("66ecff")
	if kind == "rubber": color = Color("90ff69")
	if kind == "break": color = Color("ff6857")
	match zone:
		0:
			for x in range(0,int(width)-15,20):
				draw_rect(Rect2(x-half,20,17,36 if serial%2 else 12),Color("bbb7ab"))
			draw_line(Vector2(-half,30),Vector2(half,30),INK,4)
		1:
			draw_line(Vector2(-half,38),Vector2(half,38),INK,7)
			for x in range(0,int(width)-39,40):
				draw_polyline([Vector2(x-half,22),Vector2(x-half+20,38),Vector2(x-half+40,22)],color,4)
		2,4:
			draw_colored_polygon([Vector2(-half,20),Vector2(-half*0.65,62),Vector2(12,87),Vector2(half*0.7,49),Vector2(half,20)],Color("aaa9a5") if zone==2 else Color("85848a"))
			draw_colored_polygon([Vector2(-half,20),Vector2(-half*0.65,62),Vector2(12,87),Vector2(-15,20)],Color("4b4b50"))
		3:
			for side in [-1,1]:
				draw_rect(Rect2(side*half*0.65-33,20,66,40),Color("e3e3df"))
				draw_circle(Vector2(side*half*0.65,42),10,INK)
	draw_rect(Rect2(-half,0,width,26),INK)
	draw_rect(Rect2(-half,-3,width,32),INK,false,2)
	Pen.stroke(self,Vector2(-half,0),Vector2(half,0),color,5)
	for side in [-1,1]:
		var edge := Vector2(side*(half-20),14)
		draw_circle(edge,6,Pen.PAPER)
		draw_circle(edge,3,Pen.RED)
		if zone==0:
			Pen.hatch(self,Vector2(side*half*0.6,40),6)
		if zone==2 or zone==4:
			Pen.hatch(self,Vector2(side*half*0.4,50),8)
			draw_arc(Vector2(side*half*0.24,50),10,0,TAU,20,INK,2,true)
	var label := "%02d" % serial if serial else kind.to_upper()
	label += "    >>>" if direction>0 else ("    <<<" if direction<0 else "    ORBIT")
	draw_string(ThemeDB.fallback_font,Vector2(-half,21),label,HORIZONTAL_ALIGNMENT_CENTER,width,16,color)
	if collapse>0:
		draw_line(Vector2(-half,4),Vector2(half-width*collapse/1.2,4),Color.WHITE,4)
