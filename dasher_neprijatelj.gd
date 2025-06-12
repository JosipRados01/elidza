extends CharacterBody2D

enum State { POSITIONING, DASHING }
var state = State.POSITIONING

# === CONFIGURABLE PARAMETERS ===
var health := 100
var damage := 10

var dash_speed := 1100
var position_speed := 450

const ORBIT_RADIUS := 500.0           # Distance to keep from the player
const ORBIT_SPEED := 1.5              # Orbiting rotation speed in radians/sec
const POSITIONING_DURATION := 5.0     # How long the enemy stays in POSITIONING state
const DASH_DURATION := 0.7           # How long the DASH lasts

# === INTERNAL STATE ===
var knockback_velocity := Vector2.ZERO
var knockback_timer := 0.0
var facing_right := false
var flank_sign := 1.0
var dash_direction := Vector2.ZERO

@onready var player = get_node("/root/Game/Player")
@onready var dash_timer = $DashTimer
@onready var dasher = %"Dasher Sprite"

func _ready():
	flank_sign = 1.0 if randf() > 0.5 else -1.0
	dash_timer.wait_time = POSITIONING_DURATION
	dash_timer.start()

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
				
				# Basic movement toward orbiting position
				var move_direction = global_position.direction_to(target_position).normalized()
				
				# Avoid overlapping with other enemies
				var repulsion = get_repulsion_vector(%KlosarDetektor, self) * delta
				# Combine desired movement with repulsion
				var final_direction = (move_direction + repulsion * 2.0).normalized()  # Tune the weight (2.0) as needed
				velocity = final_direction * position_speed


			State.DASHING:
				velocity = dash_direction * dash_speed

	if state == State.POSITIONING:
		dasher.play_walk_animation()
	elif state == State.DASHING:
		dasher.call_deferred("play_attack_animation")

	move_and_slide()
	
	# Flip sprite based on player's position
	var dasherSprite = %"Dasher Sprite"
	if player.global_position.x > global_position.x and !facing_right:
		facing_right = true
		dasherSprite.scale.x *= -1
	elif player.global_position.x < global_position.x and facing_right:
		facing_right = false
		dasherSprite.scale.x *= -1
	
	# Perspektivno skaliranje po Y osi
	var min_y = 92.0  # gornja granica mape
	var max_y = 1140.0  # donja granica mape
	var min_scale = 1.0
	var max_scale = 2.1
	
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
	
	knockback_velocity = knockback_direction.normalized() * knockback_ammount
	var knockback_duration = knockback_ammount / 4000.0
	knockback_timer = knockback_duration

	if health < 1:
		die()


signal enemy_died

func die():
	GameData.run_data.dashera_ubijeno += 1
	GameData.add_xp(10)
	emit_signal("enemy_died", self)
	queue_free()

func _on_area_2d_body_entered(body: Node2D):
	dasher.play_attack_animation()
