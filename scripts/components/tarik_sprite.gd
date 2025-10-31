extends Node2D

var attack_animation_playing = false

func play_walk_animation():
	%AnimationPlayer.play("run")

func play_attack_animation():
	%AnimationPlayer.play("shoot")

# Called by animation system during shoot animation
func shoot_at_enemy():
	# Get the parent Tarik and have him fire his weapon
	var tarik = get_parent()
	if not tarik:
		return
	
	if not tarik.current_weapon or not tarik.current_weapon.has_method("attack"):
		return
	
	if not tarik.current_target or not is_instance_valid(tarik.current_target):
		return
	
	tarik.current_weapon.attack()

func shoot():
	# Legacy function for compatibility
	shoot_at_enemy()

func get_any_enemy():
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy != get_parent():  # Don't target yourself (Tarik is no longer an enemy)
			return enemy
	return null
