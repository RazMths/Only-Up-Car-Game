extends Node2D

const Pen = preload("res://scripts/art/ink.gd")
var detailed := true
var drift := 0.0
var last := Vector2.INF
var previous_zoom := 0.0
var previous_size := Vector2.ZERO
var wind_time := 0.0

func _process(dt):
	var camera := get_parent() as Camera2D
	var size := get_viewport_rect().size
	drift += dt*7
	wind_time += dt
	var moving := last.distance_squared_to(camera.position)>0.5
	var clouds := detailed and camera.position.y>-4000 and wind_time>=0.05
	if not moving and not clouds and absf(previous_zoom-camera.zoom.x)<0.001 and size==previous_size:
		return
	previous_size = size
	previous_zoom = camera.zoom.x
	last = camera.position
	wind_time = 0
	queue_redraw()

func _draw():
	var camera := get_parent() as Camera2D
	var half := get_viewport_rect().size*0.5/camera.zoom
	var pos := camera.position
	var night := smoothstep(2600,5100,-pos.y)
	draw_rect(Rect2(-half-Vector2.ONE*18,half*2+Vector2.ONE*36),Color("f8f6ec").lerp(Color("1b1b20"),night))
	if not detailed:
		return
	if night>0:
		for i in 110:
			var p := Vector2(wrapf(i*127.36-pos.x*0.08,-half.x,half.x),wrapf(i*i*17.47-pos.y*0.08,-half.y,half.y))
			var light := Color(Pen.PAPER,night)
			draw_circle(p,0.7+i%3*0.48,light)
			if i%11==0:
				draw_line(p-Vector2(6,0),p+Vector2(6,0),light,1)
				draw_line(p-Vector2(0,7),p+Vector2(0,7),light,1)
		var planet := Vector2(-half.x*0.62-pos.x*0.07,half.y*0.12-(pos.y+5900)*0.036)
		draw_circle(planet,145,Color(Pen.PAPER,night),true,-1,true)
		draw_circle(planet+Vector2(-11,6),132,Color(Color("79797b"),night),true,-1,true)
		for i in 7:
			var spot := planet+Vector2.from_angle(i*4.1)*(32+i*12)
			draw_circle(spot,9+i%3*8,Color(Color("535355"),night))
			Pen.hatch(self,spot,4,Color(Pen.BLACK,night))
		draw_set_transform(planet,-0.26,Vector2(1,0.22))
		draw_arc(Vector2.ZERO,209,-0.8,3.9,90,Color(Pen.PAPER,night),6,true)
		draw_arc(Vector2.ZERO,222,-0.85,4,90,Color(Pen.PAPER,night),2,true)
		draw_set_transform(Vector2.ZERO)
	if night>=0.99:
		return
	var sun := Vector2(half.x*0.55-pos.x*0.06,-half.y*0.46)
	draw_circle(sun,63,Color(Color.WHITE,1-night))
	for i in 25:
		var axis := Vector2.from_angle(i*TAU/25)
		draw_line(sun+axis*71,sun+axis*(78+i%4*4),Color(0.3,0.28,0.27,1-night),1.6,true)
	draw_arc(sun,63,0,TAU,80,Color(Pen.BLACK,1-night),2,true)
	for layer in [1,2]:
		var shift: Vector2 = pos*(0.12*layer)
		var tint := Color("e4e2db") if layer==1 else Color("cfcec8")
		tint.a = 1-night
		var start := floori((shift.x-half.x)/360)
		for i in range(start-1,start+ceili(half.x*2/360)+3):
			var x := i*360-shift.x
			var y: float = -120+layer*82+sin(i*7.5+layer)*91-shift.y*0.55
			if x+300 < -half.x or x-324 > half.x or y>half.y:
				continue
			var tip := Vector2(x,y)
			var ridge := PackedVector2Array([tip+Vector2(-324,245),tip+Vector2(-91,76),tip+Vector2(-68,78),tip,tip+Vector2(43,58),tip+Vector2(70,69),tip+Vector2(300,245)])
			var outline := ridge.duplicate()
			ridge.append(tip+Vector2(300,990))
			ridge.append(tip+Vector2(-324,990))
			draw_colored_polygon(ridge,tint)
			draw_polyline(outline,Color(0.46,0.45,0.44,0.65*(1-night)),1.6,true)
			Pen.hatch(self,tip+Vector2(-14,33),7,Color(0.45,0.44,0.43,1-night))
		if night>0.48:
			continue
		for i in 4:
			var cloud := Vector2(wrapf(i*317+layer*161+drift*layer-shift.x,-half.x-140,half.x+140),wrapf(i*199+layer*153-shift.y-215,-half.y-45,half.y+45))
			for k in 4:
				draw_circle(cloud+Vector2(k*27,0),[18,33,25,14][k],Color(Color.WHITE,1-night))
			Pen.stroke(self,cloud-Vector2(27,-12),cloud+Vector2(118,12),Color(0.45,0.44,0.43,1-night),1.3)
