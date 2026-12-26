extends Camera2D

@onready var target = $"../Car"

func _process(dt):
	var aim := Vector2(clampf(target.linear_velocity.x*0.24,-190,190),-68)
	position = position.lerp(target.position + aim,1-exp(-7*dt))
