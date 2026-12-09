extends CharacterBody2D
var base_run_speed = 250.0
var accel = 15
var decel = 45
var jump_vel = -400.0

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

	if Input.is_action_just_pressed("up") and is_on_floor():
		velocity.y = jump_vel

	var direction := Input.get_axis("left", "right")
	if direction:
		velocity.x = move_toward(velocity.x, direction * base_run_speed, accel)
	else:
		velocity.x = move_toward(velocity.x, 0, decel)
	
	if Input.is_action_just_pressed("Shoot"):
		pass
	
	move_and_slide()
