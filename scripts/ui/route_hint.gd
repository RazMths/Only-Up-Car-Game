extends Node2D

var world
var next := 0

func _process(_dt):
	if not is_instance_valid(world.car):
		return
	var car = world.car
	if car.get_node("Thrusters").grounded:
		for i in world.PADS.size():
			var pad: Vector3 = world.PADS[i]
			if absf(car.position.y+40-pad.y)<18 and absf(car.position.x-pad.x)<pad.z/2:
				next = i+1
		if car.position.y>-70:
			next = 0
	queue_redraw()

func _draw():
	if next>=world.PADS.size() or not is_instance_valid(world.car):
		return
	var pad: Vector3 = world.PADS[next]
	var target := Vector2(pad.x,pad.y)
	var camera := world.get_node("Camera") as Camera2D
	var screen := camera.get_canvas_transform()*target
	var size := get_viewport_rect().size
	var point := screen.clamp(Vector2(90,115),size-Vector2(90,82))
	if screen.distance_to(point)<30:
		return
	var arrow := (screen-point).normalized()
	draw_rect(Rect2(point-Vector2(64,14),Vector2(128,28)),Color("162c42"))
	draw_string(ThemeDB.fallback_font,point+Vector2(-64,6),"%02d   %.1f m" % [next+1,target.distance_to(world.car.position+Vector2.DOWN*40)/100],HORIZONTAL_ALIGNMENT_CENTER,128,16,Color.WHITE)
	var edge := point+arrow*minf(65/maxf(0.01,absf(arrow.x)),15/maxf(0.01,absf(arrow.y)))
	draw_colored_polygon([edge+arrow*12,edge+arrow.orthogonal()*8,edge-arrow.orthogonal()*8],Color("ffce61"))
