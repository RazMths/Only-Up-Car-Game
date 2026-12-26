extends Node2D

const Pen = preload("res://scripts/art/ink.gd")
const INK = Pen.BLACK
const WHITE = Pen.PAPER

func panel(coords: Array, fill: Color, weight := 2.0):
	var p := PackedVector2Array()
	for i in range(0,coords.size(),2):
		p.append(Vector2(coords[i],coords[i+1]))
	draw_colored_polygon(p,fill)
	p.append(p[0])
	draw_polyline(p,INK,weight,true)

func _draw():
	var car := get_parent()
	if car.get_node("Thrusters").grounded:
		draw_set_transform(Vector2(0,40),0,Vector2(1,0.08))
		draw_circle(Vector2.ZERO,64,Color(0,0,0,0.32))
		draw_set_transform(Vector2.ZERO)
	# Roof rack, split windshield, fenders and running board.
	panel([-61,-10,-60,-18,-34,-19,-23,-34,12,-34,34,-18,57,-14,64,-8,62,6,-60,6],Pen.RED,3)
	panel([-31,-18,-20,-30,11,-30,28,-17],INK)
	panel([-16,-28,-7,-28,-8,-20,-23,-20],WHITE,1)
	panel([-3,-28,10,-28,21,-20,-4,-20],WHITE,1)
	draw_line(Vector2(0,-20),Vector2(6,-28),Color("a7aeaf"),3)
	draw_line(Vector2(-21,-36),Vector2(11,-36),INK,3)
	panel([-17,-14,15,-14,10,5,-22,5],WHITE,1.5)
	draw_string(ThemeDB.fallback_font,Vector2(-14,1),"06",HORIZONTAL_ALIGNMENT_CENTER,22,15,INK)
	panel([-54,3,52,3,47,9,-50,9],INK)
	for x in [-42,42]:
		panel([x-21,1,x-13,-11,x+11,-11,x+21,1,x+17,5,x+8,-5,x-10,-5,x-17,5],WHITE)
	Pen.hatch(self,Vector2(-58,-10),3)
	draw_circle(Vector2(59,-8),5,INK)
	draw_circle(Vector2(59,-8),3,WHITE)
	draw_colored_polygon([Vector2(64,-11),Vector2(119,-19),Vector2(119,3),Vector2(64,-5)],Color(1,0.98,0.83,0.25))
	for axle in [car.get_node("Rear"),car.get_node("Front")]:
		var p: Vector2 = axle.position+Vector2.DOWN*axle.travel
		var top := Vector2(p.x*0.65,5)
		draw_line(top,p,INK,6,true)
		draw_dashed_line(top,p,WHITE,3,2,true,true)
		draw_set_transform(p,axle.wheel.angle)
		draw_circle(Vector2.ZERO,20.5,WHITE,true,-1,true)
		draw_circle(Vector2.ZERO,19,INK,true,-1,true)
		for i in 14:
			var n := Vector2.from_angle(i*TAU/14)
			draw_line(n*16,n*20,INK,6,true)
			if i%2==0:
				draw_line(n*6,n*11,WHITE,3,true)
		draw_arc(Vector2.ZERO,12,0,TAU,32,WHITE,2,true)
		draw_circle(Vector2.ZERO,6,Pen.RED,true,-1,true)
		draw_circle(Vector2.ZERO,2,WHITE)
		draw_set_transform(Vector2.ZERO)
		if car.debug:
			draw_line(p,p+Vector2.UP*axle.load_force/100,Color.LIME,3)
	if car.debug:
		draw_circle(car.center_of_mass,5,Color.YELLOW)
