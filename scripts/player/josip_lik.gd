extends Node2D

func play_walk_animation():
	%AnimationPlayer.play("run")

func play_walk_sound():
	if not $sfx_walk.playing:
		$sfx_walk.pitch_scale = randf_range(1.2, 1.4)
		$sfx_walk.play()

func stop_walk_sound():
	if $sfx_walk.playing:
		$sfx_walk.stop()

func play_hurt_sound():
	$sfx_hurt.pitch_scale = randf_range(0.75, 1.1)
	$sfx_hurt.volume_db = randf_range(-5.0, 0.0)
	$sfx_hurt.play()

func play_idle_animation():
	%AnimationPlayer.play("idle")

func _ready():
	$AnimationPlayer.connect("animation_finished", Callable(self, "_on_attack_finished"))


func equip_weapon(weapon_scene: PackedScene, is_ranged_weapon: bool):
	for child in %WeaponSlot.get_children():
		child.free()  # instantly removes

	var weapon = weapon_scene.instantiate()

	# Set weapon owner to player (for separate level tracking from Tarik)
	if "weapon_owner" in weapon:
		weapon.weapon_owner = "player"

	if is_ranged_weapon:
		weapon.rotation = deg_to_rad(-46)

	%WeaponSlot.add_child(weapon)
	
	# Fix weapon scaling - counteract arm's enlargement effect
	var original_weapon_scale = weapon.scale
	var arm = %desna_ruka
	if arm:
		var arm_scale = arm.scale
		var scale_multiplier = 2.0  # Adjust to get closer to (1,1)
		weapon.scale.x = (1.0 / arm_scale.x) * scale_multiplier
		var arm_ratio = arm_scale.y / arm_scale.x
		weapon.scale.y = ((1.0 / arm_scale.y) * arm_ratio) * scale_multiplier

# Get the currently equipped weapon instance
func get_current_weapon():
	var weapon_slot = %WeaponSlot
	if weapon_slot.get_child_count() > 0:
		return weapon_slot.get_child(0)
	return null


func point_hands_toward_mouse(facing_right):
	var arm = %desna_ruka
	var global_mouse_pos = get_global_mouse_position()
	var to_mouse = global_mouse_pos - arm.global_position
	var angle = to_mouse.angle()

	if facing_right:
		# this is to adjust for the arm's orientation
		angle = angle - PI / 2
	else:
		# Mirror the angle horizontally
		angle = PI - angle
		# and adjust for the arm's orientation
		angle = angle - PI / 2

	arm.rotation = angle


func play_attack_animation():
	var animation_number = randi() % 2  # 0 or 1
	# The other one is realy bad and needs redoing
	animation_number = 0
	var anim_name
	var audio_name
	if animation_number == 0 :
		anim_name = "attack"
		audio_name = $sfx_slash1
	else:
		audio_name = $sfx_slash2
		anim_name = "attack2"
	
	audio_name.play()
	# Modify animation speed based on player stats for faster attack
	$AnimationPlayer.speed_scale = GameData.player_stats.melee_speed
	$AnimationPlayer.play(anim_name)

func _on_attack_finished(anim_name):
	if anim_name == "attack" or anim_name == "attack2":
		get_parent().is_attacking = false
	$AnimationPlayer.speed_scale = 1

func play_ranged_walk_animation():
	$AnimationPlayer.play("ranged_run")

func play_ranged_idle_animation():
	$AnimationPlayer.play("ranged_idle")
	
