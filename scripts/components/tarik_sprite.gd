extends Node2D

var attack_animation_playing = false

func play_walk_animation():
	%AnimationPlayer.play("run")


func play_attack_animation():
	%AnimationPlayer.play("shoot")

func shoot_at_enemy():
	print("shot at enemy")
	shoot()
	return

func shoot():
	var speed_variation = 0.2
	# Get the enemy target from the parent
	var target = get_parent().current_target
	if not target:
		return

	var bullet_scene = preload("res://scenes/weapons/metak.tscn")
	var bullet = bullet_scene.instantiate()
	get_tree().current_scene.add_child(bullet)

	var fire_point = %fire_point
	bullet.global_position = fire_point.global_position

	var target_pos = target.global_position
	target_pos.y -= 200  # Aim above the enemy
	var base_direction = target_pos - fire_point.global_position
	var direction = base_direction.normalized()

	var speed_multiplier = randf_range(1.0 - speed_variation, 1.0 + speed_variation)

	bullet.direction = direction
	bullet.speed *= speed_multiplier
	bullet.rotation = direction.angle()

func get_any_enemy():
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy != get_parent():
			return enemy
	
	return

func point_hands_toward_enemy(facing_right):
	var target = get_any_enemy()
	if not target:
		return

	var arm = %LijevaRuka
	var target_pos = target.global_position
	target_pos.y -= 200
	var to_enemy = target_pos - arm.global_position
	var angle = to_enemy.angle()

	if facing_right:
		angle = PI - angle
	angle -= PI / 2

	arm.rotation = angle


func point_hands_toward_player(facing_right):
	var arm = %LijevaRuka
	var player_pos = GameData.player.global_position
	player_pos.y -= 200  # aim 100 pixels above the player
	var to_player = player_pos - arm.global_position
	var angle = to_player.angle()

	if facing_right:
		angle = PI - angle
	angle -= PI / 2  # adjust for the arm's orientation

	arm.rotation = angle
