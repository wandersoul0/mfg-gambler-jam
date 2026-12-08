extends CharacterBody2D
var base_run_speed = 250.0
var accel = 15
var decel = 45
var jump_vel = -400.0
var ground_pound_vel = 750
var is_ground_pounding = false

func groundPound():
	is_ground_pounding = true
	velocity.x = 0
	await get_tree().create_timer(0.1).timeout
	velocity.y = ground_pound_vel

func _physics_process(delta: float) -> void:
	if not is_on_floor() and is_ground_pounding == false:
		velocity += get_gravity() * delta
		
	if is_on_floor() and is_ground_pounding == true:
		is_ground_pounding = false
		await get_tree().create_timer(0.1).timeout

	if Input.is_action_just_pressed("up") and is_on_floor():
		velocity.y = jump_vel
		
	if Input.is_action_just_pressed("down") and not is_on_floor() and is_ground_pounding == false:
		groundPound()
	if is_ground_pounding == false:
		var direction := Input.get_axis("left", "right")
		if direction:
			velocity.x = move_toward(velocity.x, direction * base_run_speed, accel)
		else:
			velocity.x = move_toward(velocity.x, 0, decel)	

	move_and_slide()
