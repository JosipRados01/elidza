extends CharacterBody2D

# === TARIK - YOUR LOYAL COMPANION ===
# Tarik follows you around and helps you fight enemies
# He cannot be hurt or killed

var move_speed := 200
var follow_distance := 150.0  # How close Tarik stays to the player
var max_follow_distance := 300.0  # Max distance before he hurries to catch up

# === INTERNAL ===
var facing_right := false
var is_attacking := false
var current_anim := ""
var current_target = null
var current_weapon = null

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
	
	# Equip Tarik with a pixel pistol
	equip_weapon("pixel_pistol")

func equip_weapon(weapon_name: String):
	# Remove old weapon if exists
	if current_weapon:
		current_weapon.queue_free()
	
	# Get weapon scene from WeaponRegistry
	var weapon_scene = WeaponRegistry.get_weapon_scene(weapon_name)
	if not weapon_scene:
		print("ERROR: Could not find weapon: ", weapon_name)
		return
	
	# Instantiate and attach weapon
	current_weapon = weapon_scene.instantiate()
	var weapon_slot = sprite.get_node("Tijelo/LijevaRuka/WeaponSlot")
	
	# Remove the old static pistol sprite
	var old_pistol = weapon_slot.get_node_or_null("Pistolj")
	if old_pistol:
		old_pistol.queue_free()
	
	weapon_slot.add_child(current_weapon)
	
	# Fix weapon orientation once - mirror it vertically to be right-side up
	current_weapon.scale.y = -abs(current_weapon.scale.y)
	
	# Set weapon as AI-controlled (not player-controlled)
	if "is_player_controlled" in current_weapon:
		current_weapon.is_player_controlled = false
	
	print("Tarik equipped with: ", weapon_name)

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

	# Look for enemies to shoot at
	var nearest_enemy = find_nearest_enemy()
	
	if is_attacking:
		# Stay still while attacking
		velocity = Vector2.ZERO
		move_and_slide()
		
		if current_target and current_target.is_inside_tree():
			face_toward(current_target.global_position)
			aim_weapon_at_target(current_target)
		
		return

	# Combat behavior - shoot at enemies
	if nearest_enemy and current_weapon and current_weapon.can_attack():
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
		# Close enough to player, look for enemies to face and aim at
		if nearest_enemy:
			face_toward(nearest_enemy.global_position)
			aim_weapon_at_target(nearest_enemy)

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
	if not current_weapon or not current_weapon.can_attack():
		return
		
	is_attacking = true
	current_target = enemy
	
	# Aim the weapon at the enemy
	aim_weapon_at_target(enemy)
	
	# Start the shooting animation (which will call sprite.shoot_at_enemy() to actually fire)
	play_anim("attack")
	
	# Wait for attack animation to finish
	await get_tree().create_timer(1.0).timeout  # Match animation duration
	is_attacking = false
	current_target = null

func aim_weapon_at_target(target):
	if not target:
		return
	
	# Get arm node to rotate
	var arm = sprite.get_node("Tijelo/LijevaRuka")
	if not arm:
		return
	
	# Use the same logic as the original pucac sprite pointing system
	var target_pos = target.global_position
	target_pos.y -= 200  # Aim above the target like the original
	var to_target = target_pos - arm.global_position
	var angle = to_target.angle()
	
	print("DEBUG: Arm pos: ", arm.global_position)
	print("DEBUG: Target pos: ", target_pos)
	print("DEBUG: Direction: ", to_target)
	print("DEBUG: Raw angle: ", rad_to_deg(angle))
	print("DEBUG: Facing right: ", facing_right)
	
	# Apply the same transformation as the original working code
	if facing_right:
		angle = PI - angle
		print("DEBUG: Flipped for facing right: ", rad_to_deg(angle))
	
	angle -= PI / 2  # Adjust for arm's orientation (keep original calculation)
	print("DEBUG: Final arm angle: ", rad_to_deg(angle))
	
	# Set arm rotation (weapon moves with the arm)
	arm.rotation = angle

func face_toward(target_pos: Vector2):
	var should_face_right = target_pos.x > global_position.x
	if should_face_right != facing_right:
		facing_right = should_face_right
		sprite.scale.x = -abs(sprite.scale.x) if facing_right else abs(sprite.scale.x)
