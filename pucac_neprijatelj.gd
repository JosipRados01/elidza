extends CharacterBody2D

# === CONFIG ===
var health := 60
var damage := 5
var move_speed := 300
var retreat_speed := 400
var shoot_cooldown := 2

const RETREAT_DISTANCE := 700.0
const SHOOT_ZONE_MIN := 300.0
const SHOOT_ZONE_MAX := 1500.0
const APPROACH_DISTANCE := 800.0

# === INTERNAL ===
var facing_right := false
var cooldown_timer := 0.0
var knockback_velocity := Vector2.ZERO
var knockback_timer := 0.0
var is_attacking := false
var current_anim := ""
var current_enemy = null

@onready var player = get_node("/root/Game/Player")
@onready var sprite = %"Pucac"
#@onready var health_bar = %HealthBar

var flank_sign := 1.0
var strafe_flip_timer := Timer.new()


func _ready():
	cooldown_timer = shoot_cooldown

	flank_sign = 1.0 if randf() > 0.5 else -1.0
	strafe_flip_timer.wait_time = 5.0
	strafe_flip_timer.one_shot = false
	strafe_flip_timer.timeout.connect(_on_strafe_flip)
	add_child(strafe_flip_timer)
	strafe_flip_timer.start()
	

func _on_strafe_flip():
	flank_sign *= -1.0


func play_anim(anim_name: String):
	if current_anim == anim_name:
		return
	current_anim = anim_name
	match anim_name:
		"walk":
			sprite.play_walk_animation()
		"attack":
			sprite.play_attack_animation()

func _physics_process(delta):
	if knockback_timer > 0:
		velocity = -knockback_velocity
		knockback_timer -= delta
		move_and_slide()
		return

	var to_player = player.global_position - global_position
	var distance = to_player.length()
	var direction = to_player.normalized()

	cooldown_timer -= delta

	if is_attacking:
		# Lock position while attacking
		velocity = Vector2.ZERO
		move_and_slide()

		# Keep facing the current enemy if valid
		if current_enemy and current_enemy.is_inside_tree():
			face_toward(current_enemy.global_position)
			sprite.point_hands_toward_enemy(facing_right)


		return  # Skip movement or behavior while attacking



	# Reset velocity
	velocity = Vector2.ZERO

	if distance >= SHOOT_ZONE_MIN and distance <= SHOOT_ZONE_MAX:
		if cooldown_timer <= 0:
			
			shoot()  # shoot will set is_attacking = true if needed
			# We don't move during this frame
			return
		else:
			# Strafe around player
			var perpendicular = Vector2(-direction.y, direction.x)
			var strafe_direction = perpendicular * flank_sign
			velocity = strafe_direction.normalized() * move_speed * 0.6

	elif distance < RETREAT_DISTANCE:
		velocity = -direction * retreat_speed

	elif distance > APPROACH_DISTANCE:
		velocity = direction * move_speed
	
	# Point in the direction of movement (only when not attacking)
	if velocity.length() > 0.1:
		face_toward(global_position + velocity)
		sprite.point_hands_toward_enemy(facing_right)

	play_anim("walk")
	move_and_slide()


	# Perspective scaling
	var min_y = 92.0
	var max_y = 1140.0
	var min_scale = 1.4
	var max_scale = 2.4
	var t = clamp((global_position.y - min_y) / (max_y - min_y), 0.0, 1.0)
	var new_scale = lerp(min_scale, max_scale, t)
	scale = Vector2(new_scale, new_scale)

func shoot():
	is_attacking = true
	cooldown_timer = shoot_cooldown
	
	# Lock onto enemy during attack
	current_enemy = sprite.get_any_enemy()
	if not current_enemy:
		is_attacking = false
		return

	play_anim("attack")

	# Wait for attack animation to finish before allowing another
	await get_tree().create_timer(1).timeout
	is_attacking = false
	current_enemy = null  # Reset after attack ends


func face_toward(target_pos: Vector2):
	var should_face_right = target_pos.x > global_position.x
	if should_face_right != facing_right:
		facing_right = should_face_right
		sprite.scale.x = -abs(sprite.scale.x) if facing_right else abs(sprite.scale.x)
