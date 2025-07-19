extends CharacterBody2D

enum State { POSITIONING, DASHING }
var state = State.POSITIONING

# === CONFIGURABLE PARAMETERS ===
var health := 100
var damage := 10

var dash_speed := 1100
var position_speed := 450

const ORBIT_RADIUS := 500.0
const ORBIT_SPEED := 1.5
const POSITIONING_DURATION := 5.0
const DASH_DURATION := 0.7

# === BASE COLLISION SHAPE DIMENSIONS ===
const BASE_COLLIDER_HEIGHT := 70.0
const BASE_COLLIDER_RADIUS := 18.0

# === INTERNAL STATE ===
var knockback_velocity := Vector2.ZERO
var knockback_timer := 0.0
var facing_right := false
var flank_sign := 1.0
var dash_direction := Vector2.ZERO

@onready var player = get_node("/root/Game/Player")
@onready var dash_timer = $DashTimer
@onready var dasher = %"Dasher Sprite"
@onready var collider = $HurtBox/CollisionShape2D

func _ready():
	flank_sign = 1.0 if randf() > 0.5 else -1.0
	dash_timer.wait_time = POSITIONING_DURATION
	dash_timer.start()
	
	#add to enemy group
	add_to_group("enemies")


func _on_DashTimer_timeout():
	if state == State.POSITIONING:
		dash_direction = global_position.direction_to(player.global_position).normalized()
		state = State.DASHING
		dash_timer.wait_time = DASH_DURATION
	else:
		flank_sign = 1.0 if randf() > 0.5 else -1.0
		state = State.POSITIONING
		dash_timer.wait_time = POSITIONING_DURATION
	dash_timer.start()

func _physics_process(delta):
	if knockback_timer > 0:
		velocity = -knockback_velocity
		knockback_timer -= delta
	else:
		match state:
			State.POSITIONING:
				var to_enemy = global_position - player.global_position
				to_enemy = to_enemy.normalized() * ORBIT_RADIUS
				var angle_offset = ORBIT_SPEED * delta * flank_sign
				to_enemy = to_enemy.rotated(angle_offset)
				var target_position = player.global_position + to_enemy
				
				var move_direction = global_position.direction_to(target_position).normalized()
				var repulsion = get_repulsion_vector(%KlosarDetektor, self) * delta
				var final_direction = (move_direction + repulsion * 2.0).normalized()
				velocity = final_direction * position_speed

			State.DASHING:
				velocity = dash_direction * dash_speed

	if state == State.POSITIONING:
		dasher.play_walk_animation()
	elif state == State.DASHING:
		dasher.call_deferred("play_attack_animation")

	move_and_slide()
	
	# Flip sprite based on player's position
	if player.global_position.x > global_position.x and !facing_right:
		facing_right = true
		dasher.scale.x *= -1
	elif player.global_position.x < global_position.x and facing_right:
		facing_right = false
		dasher.scale.x *= -1
	

	# Perspektivno skaliranje cijelog entiteta
	var min_y = 92.0
	var max_y = 1140.0
	var min_scale = 1.4
	var max_scale = 2.4

	var t = clamp((global_position.y - min_y) / (max_y - min_y), 0.0, 1.0)
	var new_scale = lerp(min_scale, max_scale, t)

	# Primijeni skaliranje na cijelog Dashera
	scale = Vector2(new_scale, new_scale)

func get_repulsion_vector(area2d: Area2D, self_node: Node) -> Vector2:
	var repulsion = Vector2.ZERO
	var overlapping = area2d.get_overlapping_areas()

	var influence_radius = 100.0
	var repulsion_strength = 20.0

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
				var strength = (1.0 - distance / influence_radius)
				repulsion += diff.normalized() * strength

	if repulsion.length() > 0:
		repulsion = repulsion.normalized() * repulsion_strength

	return repulsion

func take_damage(damage: float, knockback_direction, knockback_ammount): 
	health -= damage
	%HealthBar.value = health
	flash_red()
	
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
	for child in dasher.get_children():
		if child is Sprite2D:
			child.modulate = Color(1, 0.6, 0.6)  # red tint

	await get_tree().create_timer(0.06).timeout

	for child in dasher.get_children():
		if child is Sprite2D:
			child.modulate = Color(1, 1, 1)  # reset to normal


signal enemy_died

func die():
	GameData.run_data.dashera_ubijeno += 1
	GameData.add_xp(10)
	emit_signal("enemy_died", self)

	var sfx = $sfx_die.duplicate()
	sfx.global_position = global_position
	sfx.pitch_scale = randf_range(0.65, 1.05)
	sfx.volume_db = randf_range(-2.0, 0.0)

	get_tree().current_scene.add_child(sfx)
	sfx.play()
	sfx.finished.connect(Callable(sfx, "queue_free"))

	queue_free()
