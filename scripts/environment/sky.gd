extends Node2D

func _process(_dt):
	queue_redraw()

func _draw():
	var camera := get_parent() as Camera2D
	var half := get_viewport_rect().size * 0.5 / camera.zoom
	var pos := camera.position
	var night := smoothstep(2650,5200,-pos.y)
	draw_rect(Rect2(-half-Vector2.ONE*18,half*2+Vector2.ONE*36),Color("89ccdf").lerp(Color("111530"),night))
	if night>0:
		for i in 120:
			var star := Vector2(wrapf(i*127.36-pos.x*0.08,-half.x,half.x),wrapf(i*i*17.47-pos.y*0.08,-half.y,half.y))
			draw_circle(star,0.8+i%3*0.44,Color(1,1,1,night*0.8))
		var planet := Vector2(-half.x*0.6,half.y*0.8)
		draw_circle(planet,155,Color(0.3,0.72,0.94,night))
		draw_circle(planet+Vector2(5,10),151,Color(0.1,0.27,0.6,night))
	if night>=1:
		return
	draw_circle(Vector2(half.x*0.62,-half.y*0.48),62,Color(Color("fff2ba"),1-night))
	for layer in range(1,3):
		var shift := pos * (0.12*layer)
		var tint := Color("bce4e7") if layer==1 else Color("70b4c6")
		var stride := 420
		var start := floori((shift.x-half.x)/stride)
		for i in range(start-1,start+ceili(half.x*2/stride)+3):
			var x := i*stride-shift.x
			var y := -140 + layer*95 + sin(i*7.5+layer)*85 - shift.y*0.45
			var bottom := maxf(half.y+50,y+400)
			tint.a = 1-night
			draw_colored_polygon([Vector2(x-555,bottom),Vector2(x,y),Vector2(x+555,bottom)],tint)
			var cloud := Vector2(x+90,wrapf(i*173-shift.y-160,-half.y-45,half.y+45))
			draw_line(cloud,cloud+Vector2(100,0),Color(1,1,1,0.38*(1-night)),12,true)
