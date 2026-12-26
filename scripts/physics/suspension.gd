extends Node2D

const Wheel = preload("res://scripts/physics/wheel.gd")
var wheel := Wheel.new()
var travel := 30.0
var load_force := 0.0
var touching := false

var query := PhysicsRayQueryParameters2D.create(Vector2.ZERO, Vector2.DOWN, 1)

func solve(body: RigidBody2D, dt: float, drive: float, brake: float):
	var down := body.transform.y
	var space := get_world_2d().direct_space_state
	query.collision_mask = body.collision_mask
	var contact := {}
	travel = body.extension
	# Sample the circular tread, keeping the earliest support along the strut.
	for offset in [-16,-8,0,8,16]:
		var depth := sqrt(400.0-offset*offset)
		query.from = global_position + body.transform.x * offset
		query.to = query.from + down * (body.extension + depth)
		var hit := space.intersect_ray(query)
		if hit.is_empty() or hit.normal.dot(-down)<0.35:
			continue
		var length := query.from.distance_to(hit.position)-depth
		if length < travel:
			travel = maxf(0,length)
			contact = hit
	load_force = 0
	touching = false
	var speed := 0.0
	var limit := 0.0
	var point := Vector2.ZERO
	var tangent := Vector2.RIGHT
	if not contact.is_empty():
		var normal: Vector2 = contact.normal
		touching = true
		point = contact.position - body.global_position
		var lever := point - body.center_of_mass.rotated(body.rotation)
		var velocity := body.linear_velocity - lever.orthogonal() * body.angular_velocity
		tangent = Vector2(-normal.y, normal.x)
		if contact.collider is AnimatableBody2D:
			var deck := contact.collider as AnimatableBody2D
			velocity -= deck.constant_linear_velocity - (contact.position-deck.global_position).orthogonal()*deck.constant_angular_velocity
		speed = velocity.dot(tangent)
		var spring: float = (body.extension - travel) * body.stiffness
		load_force = clampf(spring - velocity.dot(normal) * body.damping, 0, body.mass * 6000)
		body.apply_force(normal * load_force, point)
		limit = (contact.collider.get_meta("surface").grip if contact.collider.has_meta("surface") else 1.0) * load_force
	var traction := wheel.step(dt, speed, drive, brake, body.wheel_inertia, limit)
	if touching:
		body.apply_force(tangent * traction, point)
