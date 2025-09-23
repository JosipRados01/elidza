extends CharacterBody2D

# === TARIK - YOUR LOYAL COMPANION ===
# Tarik follows you around and helps you fight enemies
# He cannot be hurt or killed

var move_speed := 200
var follow_distance := 150.0  # How close Tarik stays to the player
var shoot_cooldown := 1.5
var max_follow_distance := 300.0  # Max distance before he hurries to catch up

# === INTERNAL ===
var facing_right := false
var cooldown_timer := 0.0
var is_attacking := false
var current_anim := ""
var current_target = null

@onready var sprite = %"Tarik"
var player = null

func _ready():
	# Get player reference from GameData (set by player's _ready function)
	player = GameData.player
	if not player:
		# Try alternative path as fallback
		player = get_node("/root/Game/Player")
		if not player:
			print("ERROR: Tarik can't find player!")
	
	cooldown_timer = shoot_cooldown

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
	# Make sure we have a valid player reference
	if not player:
		player = GameData.player
		if not player:
			return
		
	var to_player = player.global_position - global_position
	var distance_to_player = to_player.length()
	
	cooldown_timer -= delta

	# Look for enemies to shoot at
	var nearest_enemy = find_nearest_enemy()
	
	if is_attacking:
		# Stay still while attacking
		velocity = Vector2.ZERO
		move_and_slide()
		
		if current_target and current_target.is_inside_tree():
			face_toward(current_target.global_position)
			sprite.point_hands_toward_player(facing_right)  # Tarik aims at enemies like player does
		
		return

	# Combat behavior - shoot at enemies
	if nearest_enemy and cooldown_timer <= 0:
		var distance_to_enemy = global_position.distance_to(nearest_enemy.global_position)
		if distance_to_enemy <= 800.0:  # Shooting range
			shoot_at_enemy(nearest_enemy)
			return

	# Follow the player
	velocity = Vector2.ZERO
	
	if distance_to_player > follow_distance:
		var direction = to_player.normalized()
		
		# If player is very far, hurry to catch up
		var speed_multiplier = 1.0
		if distance_to_player > max_follow_distance:
			speed_multiplier = 2.0
		
		velocity = direction * move_speed * speed_multiplier
		face_toward(player.global_position)
		play_anim("walk")
	else:
		# Close enough to player, look for enemies to face
		if nearest_enemy:
			face_toward(nearest_enemy.global_position)
			sprite.point_hands_toward_player(facing_right)

	move_and_slide()

	# Perspective scaling
	var min_y = 92.0
	var max_y = 1140.0
	var min_scale = 1.4
	var max_scale = 2.4
	var t = clamp((global_position.y - min_y) / (max_y - min_y), 0.0, 1.0)
	var new_scale = lerp(min_scale, max_scale, t)
	scale = Vector2(new_scale, new_scale)

func find_nearest_enemy():
	var enemies = get_tree().get_nodes_in_group("enemies")
	var nearest_enemy = null
	var nearest_distance = INF
	
	for enemy in enemies:
		if enemy.is_inside_tree():
			var distance = global_position.distance_to(enemy.global_position)
			if distance < nearest_distance:
				nearest_distance = distance
				nearest_enemy = enemy
	
	return nearest_enemy

func shoot_at_enemy(enemy):
	is_attacking = true
	cooldown_timer = shoot_cooldown
	current_target = enemy
	
	play_anim("attack")
	
	# Wait for attack animation to finish
	await get_tree().create_timer(1.0).timeout
	is_attacking = false
	current_target = null

func face_toward(target_pos: Vector2):
	var should_face_right = target_pos.x > global_position.x
	if should_face_right != facing_right:
		facing_right = should_face_right
		sprite.scale.x = -abs(sprite.scale.x) if facing_right else abs(sprite.scale.x)
