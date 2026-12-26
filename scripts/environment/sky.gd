extends Node2D

func _process(_dt):
	queue_redraw()

func _draw():
	var camera := get_parent() as Camera2D
	var half := get_viewport_rect().size * 0.5 / camera.zoom
	var pos := camera.position
	draw_circle(Vector2(half.x*0.62,-half.y*0.48),62,Color("fff2ba"))
	for layer in range(1,3):
		var shift := pos * (0.12*layer)
		var tint := Color("bce4e7") if layer==1 else Color("70b4c6")
		var stride := 420
		var start := floori((shift.x-half.x)/stride)
		for i in range(start-1,start+ceili(half.x*2/stride)+3):
			var x := i*stride-shift.x
			var y := -140 + layer*95 + sin(i*7.5+layer)*85 - shift.y*0.45
			var bottom := maxf(half.y+50,y+400)
			draw_colored_polygon([Vector2(x-555,bottom),Vector2(x,y),Vector2(x+555,bottom)],tint)
			var cloud := Vector2(x+90,wrapf(i*173-shift.y-160,-half.y-45,half.y+45))
			draw_line(cloud,cloud+Vector2(100,0),Color(1,1,1,0.38),12,true)
