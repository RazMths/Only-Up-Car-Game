extends Camera2D

@export_range(0.0,0.5) var lead_seconds := 0.32
@export_range(0.65,1.0) var flight_zoom := 0.8
@export_range(0.0,10.0) var impact_pixels := 4.0
static var shake_enabled := true
@onready var target: RigidBody2D = $"../Car"
var anchor: Vector2
var shock := 0.0
var previous := Vector2.ZERO
var airborne := 0.0

func _ready():
	anchor = target.position
	position = anchor + Vector2.UP*100
	var sky := Node2D.new()
	sky.set_script(preload("res://scripts/environment/sky.gd"))
	sky.set("detailed",get_parent().get_meta("detail",true))
	sky.z_index = -10
	add_child(sky)

func toggle_shake():
	shake_enabled = not shake_enabled
	shock = 0
	offset = Vector2.ZERO

func _process(dt):
	if not is_instance_valid(target):
		return
	var v := target.linear_velocity
	var grounded: bool = target.get_node("Thrusters").grounded
	airborne = 0.0 if grounded else airborne + dt
	var flight := smoothstep(0.06,0.42,airborne)
	var scale_goal := lerpf(1,flight_zoom,flight)
	zoom = zoom.lerp(Vector2.ONE*scale_goal,1-exp(-4*dt))
	# Small suspension excursions stay inside this vertical dead zone.
	anchor.x = target.position.x
	anchor.y = clampf(anchor.y,target.position.y-7,target.position.y+7)
	var fall := smoothstep(100,820,v.y)
	var lead := Vector2(clampf(v.x*lead_seconds,-210,210),lerpf(-100,135,fall))
	position = position.lerp(anchor+lead,1-exp(-(7+fall*5)*dt))
	# Bound lag on long drops, including low frame rates.
	var margin := get_viewport_rect().size * 0.35 / zoom
	position = position.clamp(target.position-margin,target.position+margin)
	shock = maxf(0,shock-dt*5)
	var loss := previous.length()-v.length()
	if shake_enabled and loss>360 and previous.y>300:
		shock = minf(1,loss/800)
	previous = v
	offset = Vector2(sin(shock*23),cos(shock*31))*shock*impact_pixels
