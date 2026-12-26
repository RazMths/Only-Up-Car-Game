extends RigidBody2D

func _ready():
	process_mode = PROCESS_MODE_PAUSABLE
	mass = 2.0
	collision_mask = 3
	var collider := CollisionShape2D.new()
	var square := RectangleShape2D.new()
	square.size = Vector2(58,58)
	collider.shape = square
	add_child(collider)

func _draw():
	draw_rect(Rect2(-29,-29,58,58),Color("242324"))
	draw_rect(Rect2(-25,-25,50,50),Color("edeae0"),false,5)
	draw_line(Vector2(-23,23),Vector2(23,-23),Color("edeae0"),6)
