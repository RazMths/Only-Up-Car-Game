extends Node2D

@export var flame_length := 60.0
@export var side := 1.0
var last_power := 0.0
var smoke: CPUParticles2D
var dust: CPUParticles2D

func _ready():
	smoke = plume(Color("9a777473"), Vector2.DOWN, 0.42, 6)
	dust = plume(Color("a39d95"), Vector2(side, -0.2), 0.26, 4)
	dust.position.y = 26
	dust.explosiveness = 0.85

func plume(tint: Color, direction: Vector2, duration: float, size: float) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.emitting = false
	p.amount = 18
	p.lifetime = duration
	p.direction = direction
	p.spread = 22
	p.gravity = Vector2(0, -110)
	p.scale_amount_min = size
	p.scale_amount_max = size * 2
	p.color_ramp = Gradient.new()
	p.color_ramp.colors = PackedColorArray([tint, Color(tint, 0)])
	add_child(p)
	return p

func _process(_dt):
	var jets := get_parent()
	if jets.power==0 and last_power==0:
		return
	last_power = jets.power
	for p in [smoke, dust]:
		p.initial_velocity_max = 210 * jets.power
		p.initial_velocity_min = 0.6 * p.initial_velocity_max
		p.emitting = jets.power > 0 and (p == smoke or jets.grounded)
	queue_redraw()

func _draw():
	draw_rect(Rect2(-6,-5,12,9), Color("171719"))
	draw_rect(Rect2(-7,2,14,3), Color("bab8b2"))
	var length: float = flame_length * get_parent().power * (1 + 0.09 * sin(Time.get_ticks_msec()*0.06))
	if length > 0:
		for scale_factor in [1.0, 0.62, 0.33]:
			var w: float = 6 * scale_factor
			var tint := Color("df3622") if scale_factor == 1 else (Color("ffbe76") if scale_factor > 0.5 else Color.WHITE)
			draw_colored_polygon([Vector2(-w,5), Vector2(w,5), Vector2(0,5 + length*scale_factor)], tint)
