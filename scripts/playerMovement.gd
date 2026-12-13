extends CharacterBody2D
@onready var main_menu = $"../UI/mainMenu"
var playerGravity = 980
var was_on_hazard = false
var dir = 0.0
var facing_dir = 1.0
var base_run_speed = 400.0
var accel = 6000
var decel = 9000
var jump_height = 82
var jump_vel = -sqrt(2*jump_height*playerGravity)
var ground_pound_vel = 750
var is_ground_pounding = false
var is_dashing = false
var max_dashes = 1
var dash_count = 1
var dash_speed = 650.0
var dash_duration = 0.3
var dash_y_boost = -400.0
var sliding = false
var slide_accel = 2200
@export var gunPower: float;

func groundPound():
	is_ground_pounding = true
	velocity.x = 0
	velocity.y = 0
	await get_tree().create_timer(0.05).timeout
	velocity.y = ground_pound_vel
	
func dash():
	is_ground_pounding = false
	if dash_count > 0:
		is_dashing = true
		facing_dir = dir
		velocity.x = dash_speed * facing_dir
		velocity.y = dash_y_boost
		await get_tree().create_timer(dash_duration).timeout
		is_dashing = false
	
func slide(speed):
	sliding = true
	velocity.x += speed * sign(dir)

func _physics_process(delta: float) -> void:
	if global.player_active == true:
		if not is_on_floor() and is_ground_pounding == false:
			velocity += get_gravity() * delta #Gravity stuffs
		
		if Input.is_action_just_pressed("Jump") and (is_on_floor() or is_ground_pounding):
			if not is_ground_pounding:
				velocity.y = jump_vel
			is_ground_pounding = false	
			
		
			
		if Input.is_action_pressed("down") and is_on_floor() and is_ground_pounding == false:
			slide(slide_accel * delta)
		else:
			sliding = false

		if is_ground_pounding == false and is_dashing == false:
			if Input.get_axis("left", "right") != 0:
				dir = Input.get_axis("left", "right")
			if Input.get_axis("left", "right"):
				velocity.x = move_toward(velocity.x, dir * base_run_speed, accel * delta)
			else:
				velocity.x = move_toward(velocity.x, 0, decel * delta)
		
		if(Input.is_action_just_pressed("down")):
			velocity.x = 0;
			if(velocity.y < 0):
				velocity.y = 0;
			pass
		
		if Input.is_action_just_pressed("Shoot"):
			var direction = Vector2();
			direction.x = Input.get_axis("left", "right");
			direction.y = Input.get_axis("up", "down");
			direction = direction.normalized();
			direction.y = direction.y * .7;
			velocity += direction * gunPower;
			
			if(abs(velocity.x) < abs(direction.x) * gunPower):
				velocity.x = direction.x * gunPower;
			if(abs(velocity.y) < abs(direction.y) * gunPower):
				velocity.y = direction.y * gunPower;
			
			#print(direction);
			pass

		move_and_slide()
		
		#collision check with hazards
		for i in range(get_slide_collision_count()):
				var collision = get_slide_collision(i)
				var collider = collision.get_collider()

				if collider is TileMapLayer:
					var hit_pos = collision.get_position() - collision.get_normal() * 0.5
					var cell_coords = collider.local_to_map(collider.to_local(hit_pos))
					var tile_data = collider.get_cell_tile_data(cell_coords)

					if tile_data and tile_data.get_custom_data("is_hazard"):
						main_menu.die()
						break
