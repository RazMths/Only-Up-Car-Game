extends Node2D

signal impact(strength: float)

const CAPACITY := 96
enum Type { DUST, SPARK, TRACK }
class Particle:
	var kind: int
	var pos: Vector2
	var velocity: Vector2
	var lifetime: float
	var left := 0.0

var pool: Array[Particle] = []
var cursor := 0
var previous := Vector2.ZERO
var cooldown := 0.0
var interval := 0.0
var detailed := true
var rng := RandomNumberGenerator.new()
@onready var car: RigidBody2D = get_parent()

func _ready():
	top_level = true
	global_transform = Transform2D.IDENTITY
	rng.seed = 81
	for i in CAPACITY:
		pool.append(Particle.new())

func emit_particle(kind: int, pos: Vector2, velocity: Vector2, duration: float):
	var particle := pool[cursor]
	cursor = (cursor+1)%CAPACITY
	particle.kind = kind
	particle.pos = pos
	particle.velocity = velocity
	particle.lifetime = duration
	particle.left = duration

func _physics_process(dt):
	interval -= dt
	cooldown -= dt
	var speed := car.linear_velocity
	var grounded: bool = car.get_node("Thrusters").grounded
	var loss := previous.length()-speed.length()
	if cooldown<=0 and loss>125:
		var amount := clampf(loss/660,0.15,1)
		impact.emit(amount)
		cooldown = 0.18
		if detailed:
			for i in 12:
				var spark := not grounded or absf(previous.x)>absf(previous.y)
				var point := car.position+previous.normalized()*(55 if spark else 34)
				var kick := Vector2(rng.randf_range(-210,210),rng.randf_range(-240,-50))
				emit_particle(Type.SPARK if spark else Type.DUST,point,kick*amount,0.36)
	if detailed and interval<=0 and grounded and absf(speed.x)>90:
		interval = 0.045
		for axle in [car.get_node("Rear"),car.get_node("Front")]:
			if not axle.touching:
				continue
			var point: Vector2 = axle.global_position+car.transform.y*(axle.travel+19)
			emit_particle(Type.DUST,point,Vector2(-speed.x*0.09,rng.randf_range(-85,-35)),0.36)
			if car.braking or absf(axle.wheel.omega*20-speed.x)>90:
				emit_particle(Type.TRACK,point,car.transform.x*14,0.85)
	previous = speed

func _process(dt):
	if not detailed:
		return
	var changed := false
	for particle in pool:
		if particle.left<=0:
			continue
		changed = true
		particle.left -= dt
		if particle.kind!=Type.TRACK:
			particle.pos += particle.velocity*dt
			particle.velocity.y += (650 if particle.kind==Type.SPARK else 95)*dt
	if changed:
		queue_redraw()

func _draw():
	for particle in pool:
		if particle.left<=0:
			continue
		var a := particle.left/particle.lifetime
		var p := particle.pos
		match particle.kind:
			Type.DUST: draw_circle(p,3+7*(1-a),Color(0.54,0.5,0.45,a*0.55))
			Type.SPARK: draw_line(p,p-particle.velocity*0.055,Color(1,0.56,0.14,a),2,true)
			Type.TRACK: draw_line(p,p+particle.velocity,Color(0.1,0.09,0.08,a),3,true)
