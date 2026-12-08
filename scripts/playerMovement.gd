extends CharacterBody2D
var dir = 0.0
var facing_dir = 1.0
var base_run_speed = 250.0
var accel = 15
var decel = 45
var jump_vel = -400.0
var ground_pound_vel = 750
var is_ground_pounding = false
var is_dashing = false
var max_dashes = 1
var dash_count = 1
var dash_speed = 450.0
var dash_duration = 0.3
var dash_y_boost = -400.0

func groundPound():
	is_ground_pounding = true
	velocity.x = 0
	await get_tree().create_timer(0.1).timeout
	velocity.y = ground_pound_vel
	
func dash():
	if dash_count > 0:
		is_dashing = true
		facing_dir = dir
		velocity.x = dash_speed * facing_dir
		velocity.y = dash_y_boost
		await get_tree().create_timer(dash_duration).timeout
		is_dashing = false
	

func _physics_process(delta: float) -> void:
	if not is_on_floor() and is_ground_pounding == false:
		velocity += get_gravity() * delta
		
	if is_on_floor() and is_ground_pounding == true:
		is_ground_pounding = false
		await get_tree().create_timer(0.1).timeout

	if Input.is_action_just_pressed("dash"):
		dash()

	if Input.is_action_just_pressed("up") and is_on_floor():
		velocity.y = jump_vel
		
	if Input.is_action_just_pressed("down") and not is_on_floor() and is_ground_pounding == false:
		groundPound()
	if is_ground_pounding == false and is_dashing == false:
		if Input.get_axis("left", "right") != 0:
			dir = Input.get_axis("left", "right")
		if Input.get_axis("left", "right"):
			velocity.x = move_toward(velocity.x, dir * base_run_speed, accel)
		else:
			velocity.x = move_toward(velocity.x, 0, decel)	

	move_and_slide()
