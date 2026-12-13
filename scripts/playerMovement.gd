extends CharacterBody2D
class_name playerScript

@onready var main_menu = $"../UI/mainMenu"
@onready var player = $playerSprite

static var playerGravity = 980
static var basePlayerGravity = 980
var was_on_hazard = false
var dir = 0.0
var facing_dir = 1.0
static var runSpeed = 400.0
static var baseRunSpeed = 400.0
static var accel = 6000
static var baseAccel = 6000
static var decel = 9000
static var baseDecel = 9000
var jump_height = 82
var jump_vel = -sqrt(2 * jump_height * playerGravity)
var baseJumpVel = -sqrt(2 * jump_height * playerGravity)
var ground_pound_vel = 750
var is_ground_pounding = false
var is_dashing = false
var max_dashes = 2
var baseGunBullets = 2
var bulletCount = baseGunBullets
var dash_speed = 650.0
var baseDashSpeed = 650.0
var dash_duration = 0.3
var dash_y_boost = -400.0
var sliding = false
var slide_accel = 2200
var random_jump = false
var air_control = 1.0
static var baseGunPower = 1000
@export var gunPower = baseGunPower

func groundPound():
	is_ground_pounding = true
	velocity.x = 0
	velocity.y = 0
	await get_tree().create_timer(0.05).timeout
	velocity.y = ground_pound_vel
	
func slide(speed):
	sliding = true
	velocity.x += speed * sign(dir)

func _physics_process(delta: float) -> void:
	if global.player_active == true:
		if not is_on_floor() and is_ground_pounding == false:
			velocity += get_gravity() * delta

		if is_on_floor():
			is_dashing = false
			bulletCount = max_dashes
			if Input.get_axis("left", "right"):
				if player.animation != "run":
					player.play("run")
			else:
				if player.animation != "idle":
					player.play("idle")
		elif !is_dashing:
			if player.animation != "jump":
				player.animation = "jump"
				player.pause()
			player.frame = 0 if velocity.y < 0.0 else 1
		
		if Input.is_action_just_pressed("Jump") and (is_on_floor() or is_ground_pounding):
			if not is_ground_pounding:
				if random_jump == false:
					velocity.y = jump_vel
				else:
					velocity.y = randf_range(jump_vel * 1.2, jump_vel / 1.5)
			is_ground_pounding = false	

		if Input.is_action_pressed("down") and is_on_floor() and is_ground_pounding == false:
			slide(slide_accel * delta)
		else:
			sliding = false

		if Input.get_axis("left", "right") != 0:
			dir = Input.get_axis("left", "right")
			
		var current_control = 1.0 if is_on_floor() else air_control
		if Input.get_axis("left", "right"):
			velocity.x = move_toward(velocity.x, dir * runSpeed, accel * current_control * delta)
		else:
			velocity.x = move_toward(velocity.x, 0, decel * current_control * delta)
		
		if Input.is_action_just_pressed("down"):
			velocity.x = 0
			if velocity.y < 0:
				velocity.y = 0
		
		if dir != 0 and not is_dashing:
			facing_dir = sign(dir)
			player.flip_h = facing_dir < 0
		
		if Input.is_action_just_pressed("Shoot"):
			if bulletCount > 0:
				bulletCount -= 1
				player.play("dash")
				is_dashing = true
				var direction = Vector2()
				direction.x = Input.get_axis("left", "right")
				direction.y = Input.get_axis("up", "down")
				direction = direction.normalized()
				direction.y = direction.y * 0.7
				velocity += direction * gunPower
				
				if abs(velocity.x) < abs(direction.x) * gunPower:
					velocity.x = direction.x * gunPower
				if abs(velocity.y) < abs(direction.y) * gunPower:
					velocity.y = direction.y * gunPower
				
				await player.animation_finished
				await get_tree().create_timer(0.1).timeout
				is_dashing = false

		move_and_slide()
		
		# Collision check with hazards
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
						
func updateMods():
	runSpeed = baseRunSpeed
	gunPower = baseGunPower
	accel = baseAccel
	decel = baseDecel
	max_dashes = baseGunBullets
	jump_vel = baseJumpVel
	playerGravity = basePlayerGravity
	air_control = 1.0
	random_jump = false
	for mods in global.active_mods:
		if mods == "Up The Ante":
			runSpeed += 40
			accel -= 200
			decel -= 200
		if mods == "8-Ball":
			gunPower += 200
		if mods == "Sunk Costs Fallacy":
			runSpeed -= 30
		if mods == "Supercharged":
			max_dashes += 1
			gunPower -= 200
		if mods == "Loaded Dice":
			random_jump = true
		if mods == "All In":
			air_control = 0.25
		if "Death Multiplier" in global.active_mods:
			runSpeed += 50
			
