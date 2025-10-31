extends CharacterBody2D

var health;
var max_health;
var regeneration_rate = 2
var DAMAGE_RATE = 30.0
var facing_right := true
var using_ranged_weapon := true
var josip
signal health_depleated

var is_attacking = false

func _ready() -> void:
	josip = $Josip_lik
	swap_weapons()
	health = GameData.player_stats.health
	max_health = GameData.player_stats.health
	%PlayerHealthBar.max_value = max_health
	%PlayerHealthBar.value = health 
	GameData.player = self #init a reference to the player in the GameData



func _physics_process(delta: float) -> void:
	var direction = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	# Uspori kretanje po y osi
	direction.y *= 0.6
	# Normalizuj ako je neophodno da izbjegneš dijagonalnu prednost
	if direction.length() > 1:
		direction = direction.normalized()
	
	velocity = direction * 800
	move_and_slide()
	
	# Perspektivno skaliranje po Y osi
	var min_y = 92.0  # gornja granica mape
	var max_y = 1140.0  # donja granica mape
	var min_scale = 0.8
	var max_scale = 1.5

	var player_sprite = %Josip_lik
	var t = clamp((global_position.y - min_y) / (max_y - min_y), 0.0, 1.0)
	var new_scale = lerp(min_scale, max_scale, t)

	var scale_x
	if facing_right: 
		scale_x = new_scale 
	else: 
		scale_x	= -new_scale
	
	player_sprite.scale.x = scale_x
	player_sprite.scale.y = new_scale	
	
	var mouse_pos = get_global_mouse_position()
	if mouse_pos.x > global_position.x and !facing_right:
		facing_right = true
		player_sprite.scale.x *= -1
	elif mouse_pos.x < global_position.x and facing_right:
		facing_right = false
		player_sprite.scale.x *= -1
	
	if using_ranged_weapon:
		josip.point_hands_toward_mouse(facing_right)
	
	# heal the player slowly if hurt
	if health < 100:
		health += regeneration_rate * delta
		%PlayerHealthBar.value = health

	if is_attacking:
		return  # Skip animation updates while attacking

	if Input.is_action_just_pressed("swap_weapons"):
		swap_weapons()
	
	if Input.is_action_just_pressed("attack") and using_ranged_weapon == false:
		is_attacking = true
		#attack_nearby_enemies(DAMAGE_RATE)
		josip.play_attack_animation()
	elif velocity.length() > 0:
		if using_ranged_weapon:
			josip.play_ranged_walk_animation()
		else:
			josip.play_walk_animation()
		josip.play_walk_sound()
	else:
		if using_ranged_weapon:
			josip.play_ranged_idle_animation()
		else:
			josip.play_idle_animation()
		#josip.stop_walk_sound()

func swap_weapons():
	var current_melee = GameData.player_stats.current_melee_weapon
	var current_ranged = GameData.player_stats.current_ranged_weapon
	
	var melee_weapon_scene = WeaponRegistry.get_weapon_scene(current_melee)
	var ranged_weapon_scene = WeaponRegistry.get_weapon_scene(current_ranged)
	
	if not melee_weapon_scene or not ranged_weapon_scene:
		push_error("Failed to load weapon scenes")
		return
	
	if using_ranged_weapon:
		josip.equip_weapon(melee_weapon_scene, false)
	else:
		josip.equip_weapon(ranged_weapon_scene, true)
	
	using_ranged_weapon = !using_ranged_weapon

func weapon_change(weapon_name: String, is_ranged: bool):
	# Get the current weapon level before swapping
	var current_weapon = get_current_weapon()
	var current_weapon_name = ""
	var current_weapon_level = 1
	
	if current_weapon:
		if current_weapon.has_method("get_weapon_level"):
			current_weapon_level = current_weapon.get_weapon_level()
		if "weapon_name" in current_weapon:
			current_weapon_name = current_weapon.weapon_name
	
	# Update stats with new weapon name
	if is_ranged:
		GameData.player_stats.current_ranged_weapon = weapon_name
	else:
		GameData.player_stats.current_melee_weapon = weapon_name

	# Calculate target level: always base it on the current weapon's level with ±1 variance
	var variance = randi() % 3 - 1  # -1, 0, or 1
	var target_level = clamp(current_weapon_level + variance, 1, 10)
	
	print("[Player] Swapping from ", current_weapon_name, " (level ", current_weapon_level, ") to ", weapon_name, " at level ", target_level, " (variance: ", variance, ")")

	swap_weapons()  # unequip
	swap_weapons()  # equip new one
	
	# Apply the target level to the newly equipped weapon
	var new_weapon = get_current_weapon()
	if new_weapon and new_weapon.has_method("set_to_level"):
		new_weapon.set_to_level(target_level)

# Get current equipped weapon instance
func get_current_weapon():
	return josip.get_current_weapon()

# Get current weapon name and type
func get_current_weapon_info() -> Dictionary:
	var weapon_name: String
	if using_ranged_weapon:
		weapon_name = GameData.player_stats.current_ranged_weapon
	else:
		weapon_name = GameData.player_stats.current_melee_weapon
	
	return {
		"name": weapon_name,
		"is_ranged": using_ranged_weapon,
		"display_name": WeaponRegistry.get_weapon_display_name(weapon_name)
	}

func take_damage(damage):
	health -= damage
	josip.play_hurt_sound()
	#flash_red()
	
	if health < 1:
		health_depleated.emit()
	
	%PlayerHealthBar.value = health

func flash_red():
	for child in get_children():
		if child is Sprite2D:
			child.modulate = Color(1, 0.6, 0.6)  # Flash red

	await get_tree().create_timer(0.08).timeout  # wait briefly

	for child in get_children():
		if child is Sprite2D:
			child.modulate = Color(1, 1, 1)  # Reset to normal
