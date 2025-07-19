extends CharacterBody2D

var health = 100
var damage = 10
var is_attacking = false
var knockback_velocity := Vector2.ZERO
var knockback_timer := 0.0
var movement_speed = 400
var is_retreating = false
var retreating_time = 0
var flank_sign = 1.0  # Either +1 or -1
var facing_right = false

@onready var player = get_node("/root/Game/Player")

func _ready():
	
	#add to enemy group
	add_to_group("enemies")

	#%KlosarDetektor.owner = self
	#%KlosarDetektor.monitoring = true
	#%KlosarDetektor.monitorable = true


func _physics_process(delta: float) -> void:
	if knockback_timer > 0:
		velocity = -knockback_velocity
		knockback_timer -= delta
	else:
		# here we check if the enemy is retreating or not
		var direction
		if is_retreating:
			direction = player.global_position.direction_to(global_position)
			var side = direction.orthogonal().normalized()
			var flanking_direction = (direction + side * flank_sign * 0.5).normalized()
			var repulsion = get_repulsion_vector(%KlosarDetektor, self) * delta
			var final_direction = (flanking_direction + repulsion * 2.0).normalized()
			velocity = final_direction * movement_speed

			retreating_time -= delta
			if retreating_time < 0:
				retreating_time = 0
				is_retreating = false
		else:
			direction = global_position.direction_to(player.global_position)
			var repulsion = get_repulsion_vector(%KlosarDetektor, self) * delta
			var final_direction = (direction + repulsion * 2.0).normalized()
			velocity = final_direction * movement_speed

		# Flip the sprite
		if direction.x > 0 and !facing_right:
			facing_right = true
			%"Kloshar 1".scale.x *= -1
		elif direction.x < 0 and facing_right:
			facing_right = false
			%"Kloshar 1".scale.x *= -1

		
		# Play walk animation if moving
		if velocity.length() > 0 and !is_attacking:
			%"Kloshar 1".play_walk_animation()

	move_and_slide()

	# === Perspective scaling ===
	var min_y = 92.0
	var max_y = 1140.0
	var min_scale = 1.4
	var max_scale = 2.5
	var t = clamp((global_position.y - min_y) / (max_y - min_y), 0.0, 1.0)
	var new_scale = lerp(min_scale, max_scale, t)

	scale.x = new_scale
	scale.y = new_scale




func get_repulsion_vector(area2d: Area2D, self_node: Node) -> Vector2:
	var repulsion = Vector2.ZERO
	var overlapping = area2d.get_overlapping_areas()

	var influence_radius = 100.0
	var repulsion_strength = 20.0  # Tune this!

	for area in overlapping:
		if area == area2d:
			continue

		var enemy_node = area.get_parent()
		if enemy_node == self_node:
			continue

		if enemy_node and enemy_node is Node2D:
			var diff = self_node.global_position - enemy_node.global_position
			var distance = diff.length()
			if distance > 0 and distance < influence_radius:
				# Inverse falloff: closer = stronger
				var strength = (1.0 - distance / influence_radius)
				repulsion += diff.normalized() * strength

	# Scale final vector
	if repulsion.length() > 0:
		repulsion = repulsion.normalized() * repulsion_strength

	return repulsion


func take_damage(damage: float, knockback_direction, knockback_ammount): 
	health -= damage
	%HealthBar.value = health
	flash_red()
	
	# Apply knockback
	knockback_velocity = knockback_direction.normalized() * knockback_ammount
	var knockback_duration = knockback_ammount / 4000.0
	knockback_timer = knockback_duration
	
	if health < 1:
		die()
	else:
		$sfx_hit.pitch_scale = randf_range(0.95, 1.05)
		$sfx_hit.volume_db = randf_range(-2.0, 0.0)
		$sfx_hit.play(0.2)

func flash_red():
	for child in %"Kloshar 1".get_children():
		if child is Sprite2D:
			child.modulate = Color(1, 0.6, 0.6)  # red tint

	await get_tree().create_timer(0.06).timeout

	for child in %"Kloshar 1".get_children():
		if child is Sprite2D:
			child.modulate = Color(1, 1, 1)  # reset to normal


signal enemy_died

func die():
	GameData.run_data.klosara_ubijeno += 1
	GameData.add_xp(6)
	emit_signal("enemy_died", self)

	var sfx = $sfx_die.duplicate()
	sfx.global_position = global_position
	sfx.pitch_scale = randf_range(0.65, 1.05)
	sfx.volume_db = randf_range(-2.0, 0.0)
	
	get_tree().current_scene.add_child(sfx)
	sfx.play()
	sfx.finished.connect(Callable(sfx, "queue_free"))

	queue_free()


	#const SMOKE_EXPLOSION = preload("res://smoke_explosion/smoke_explosion.tscn")
	#var eksplozija = SMOKE_EXPLOSION.instantiate()
	#eksplozija.global_position = global_position
	#get_parent().add_child(eksplozija)

# bug here - enemies only attack once per detection. Knockback solves this 
func _on_area_2d_body_entered(body: Node2D) -> void:
	%"Kloshar 1".call_deferred("play_attack_animation")
	is_attacking = true
