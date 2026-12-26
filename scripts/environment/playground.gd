extends "res://scripts/environment/range.gd"

# Centre X, top Y, width. Gaps on the inside of each turn leave a fall route.
const PADS := [
	Vector3(390,-195,360), Vector3(810,-410,330), Vector3(1220,-655,360),
	Vector3(805,-895,310), Vector3(390,-1150,300), Vector3(-35,-1410,350),
	Vector3(380,-1680,280), Vector3(800,-1960,270), Vector3(1220,-2250,420)
]

func _build_track():
	course = "SWITCHBACK"
	summit = PADS[-1]
	road([-1100,-360,-1100,0,1460,0,1650,-95,1840,-95,1840,-360])
	for pad in PADS:
		var platform := StaticBody2D.new()
		var collider := CollisionShape2D.new()
		var slab := RectangleShape2D.new()
		slab.size = Vector2(pad.z, 26)
		collider.shape = slab
		collider.one_way_collision = true
		platform.collision_layer = 4
		platform.position = Vector2(pad.x, pad.y + 13)
		platform.add_child(collider)
		platform.set_meta("surface", Surface.new())
		add_child(platform)

func _draw_signs():
	for i in PADS.size():
		var pad: Vector3 = PADS[i]
		var origin := Vector2(pad.x-pad.z/2, pad.y)
		var ink := Color("172f44")
		var accent := Color("ffcf60") if i < PADS.size()-1 else Color("62ffd7")
		draw_rect(Rect2(origin,Vector2(pad.z,26)),ink)
		draw_line(origin,origin+Vector2.RIGHT*pad.z,accent,6)
		for x in [14,pad.z-14]:
			draw_circle(origin+Vector2(x,15),4,Color("769bb3"))
		var tag := "09   /   SUMMIT"
		if i+1 < PADS.size():
			tag = "%02d    %s" % [i+1,"> > >" if PADS[i+1].x>pad.x else "< < <"]
		draw_string(ThemeDB.fallback_font,origin+Vector2(0,21),tag,HORIZONTAL_ALIGNMENT_CENTER,pad.z,16,accent)
	draw_string(ThemeDB.fallback_font,Vector2(-160,40),"START     /     01    > > >",0,-1,20,Color.WHITE)
