extends Node2D

const INK := Color("112333")
func _draw():
	var car := get_parent()
	draw_colored_polygon(car.get_node("Hull").shape.points,INK)
	draw_colored_polygon([Vector2(-62,-11),Vector2(-31,-15),Vector2(36,-15),Vector2(62,-9),Vector2(62,5),Vector2(-62,5)],Color("ed363c"))
	draw_colored_polygon([Vector2(-25,-18),Vector2(-18,-31),Vector2(13,-31),Vector2(30,-18)],Color("96e1eb"))
	draw_line(Vector2(-6,-32),Vector2(-6,-16),INK,5)
	draw_line(Vector2(-4,-14),Vector2(-14,5),Color.WHITE,12)
	draw_rect(Rect2(51,-9,11,6),Color("fff799"))
	for axle in [car.get_node("Rear"),car.get_node("Front")]:
		var p: Vector2 = axle.position + Vector2.DOWN * axle.travel
		draw_line(axle.position,p,INK,9)
		draw_dashed_line(axle.position,p,Color.ORANGE,7,3)
		draw_circle(p,20,INK,true,-1,true)
		draw_circle(p,12,Color.WHITE,true,-1,true)
		draw_circle(p,9,Color("486173"))
		draw_line(p,p+Vector2.RIGHT.rotated(axle.wheel.angle)*11,Color.ORANGE,4)
		if car.debug:
			draw_line(p,p+Vector2.UP*axle.load_force/100,Color.LIME,3)
	if car.debug:
		draw_circle(car.center_of_mass,5,Color.YELLOW)
