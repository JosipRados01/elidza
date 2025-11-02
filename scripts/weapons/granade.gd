extends Area2D

# Granade thrown by Tarik - explodes on impact dealing area damage

@export var explosion_radius: float = 300.0  # Base explosion radius from collision shape
@export var base_damage: float = 50.0  # Base explosion damage
@export var gravity_acceleration: float = 980.0  # Gravity acceleration (pixels per second squared)
@export var granade_arc_speed: float = 800.0  # Controls arc height - higher = flatter arc, lower = higher arc

var target_position := Vector2.ZERO  # Where the granade is aimed
var target_y := 0.0  # Y position of the target when thrown (for explosion trigger)
var horizontal_velocity := Vector2.ZERO  # Constant horizontal movement
var vertical_velocity := 0.0  # Vertical velocity affected by gravity
var granade_level := 1  # Default level
var lifetime := 0.0  # Track how long the granade has existed
const MAX_LIFETIME := 5.0  # Disappear after 5 seconds if no explosion

# Perspective scaling constants (same as enemies/player)
const PERSPECTIVE_MIN_Y := 92.0
const PERSPECTIVE_MAX_Y := 1140.0
const PERSPECTIVE_MIN_SCALE := 0.8
const PERSPECTIVE_MAX_SCALE := 2.5

@onready var sprite = $Granade_sprite
@onready var collision_shape = $CollisionShape2D

# Explosion radius nodes (created programmatically)
var explosion_radius_area: Area2D = null
var explosion_radius_shape: CollisionShape2D = null

# Static function to spawn and configure a granade
static func spawn_granade(spawn_position: Vector2, target_position: Vector2, level: int, scene_root: Node) -> void:
	var granade_scene = preload("res://scenes/weapons/granade.tscn")
	var granade = granade_scene.instantiate()
	
	granade.global_position = spawn_position
	granade.set_target(target_position)
	granade.set_level(level)
	
	scene_root.add_child(granade)
	print("[Granade] Spawned at ", spawn_position, " targeting ", target_position, " at level ", level)

func _ready():
	# Join granade group for easy cleanup
	add_to_group("granades")
	connect("area_shape_entered", Callable(self, "_on_area_shape_entered"))
	
	# Create explosion radius area programmatically
	explosion_radius_area = Area2D.new()
	explosion_radius_area.name = "Explosion_radius"
	explosion_radius_area.collision_layer = 0
	explosion_radius_area.collision_mask = 256  # Enemy hurtboxes
	explosion_radius_area.monitoring = false  # Start disabled, enable on explosion
	add_child(explosion_radius_area)
	
	# Create collision shape for explosion radius
	explosion_radius_shape = CollisionShape2D.new()
	var circle_shape = CircleShape2D.new()
	circle_shape.radius = explosion_radius  # Use the exported base radius
	explosion_radius_shape.shape = circle_shape
	explosion_radius_area.add_child(explosion_radius_shape)
	
	print("[Granade] Created explosion radius area with base radius: ", explosion_radius)
	
	# Update the explosion radius based on level (if set before _ready)
	update_explosion_radius()
	
	# Apply rotation for visual effect
	rotation = randf_range(0, TAU)

func set_target(target_pos: Vector2):
	target_position = target_pos
	target_y = target_pos.y  # Store the Y position to trigger explosion
	calculate_arc_trajectory()

func calculate_arc_trajectory():
	# Calculate the trajectory needed to reach the target position
	var distance_to_target = target_position - global_position
	var horizontal_distance = distance_to_target.length()
	
	# Time to reach target (adjust granade_arc_speed to control arc height)
	# Higher granade_arc_speed = flatter arc, lower = higher arc
	var flight_time = horizontal_distance / granade_arc_speed
	flight_time = max(0.5, flight_time)  # Minimum flight time
	
	# Calculate constant horizontal velocity to reach target
	horizontal_velocity = distance_to_target / flight_time
	
	# Calculate initial upward velocity so that at half the flight time,
	# vertical velocity becomes zero (apex of arc)
	# Using: v = v0 - g*t, when v=0 at t=flight_time/2
	# v0 = g * (flight_time / 2)
	vertical_velocity = -gravity_acceleration * (flight_time / 2.0)
	
	print("[Granade] Arc calculated - Flight time: ", flight_time, ", Initial upward velocity: ", vertical_velocity)

func set_level(level: int):
	granade_level = max(1, level)
	# Update the explosion radius collision shape based on level
	update_explosion_radius()

func get_damage() -> float:
	# Damage scales with level (base + 10 per level)
	return base_damage + (granade_level - 1) * 10.0

func get_explosion_radius() -> float:
	# Radius increases by 5 units per level
	return explosion_radius + (granade_level) * 20.0

func update_explosion_radius():
	# Update the collision shape radius based on level
	if not explosion_radius_shape:
		print("[Granade] WARNING: explosion_radius_shape not ready yet")
		return
	
	if not explosion_radius_shape.shape:
		print("[Granade] WARNING: explosion_radius_shape.shape is null")
		return
	
	var circle_shape = explosion_radius_shape.shape as CircleShape2D
	if circle_shape:
		var new_radius = get_explosion_radius()
		circle_shape.radius = new_radius
		print("[Granade] Updated explosion radius to: ", new_radius, " (base: ", explosion_radius, ", level: ", granade_level, ")")
	else:
		print("[Granade] ERROR: explosion_radius_shape.shape is not a CircleShape2D!")

func _physics_process(delta):
	# Apply constant horizontal velocity
	position += horizontal_velocity * delta
	
	# Apply vertical velocity and gravity
	position.y += vertical_velocity * delta
	vertical_velocity += gravity_acceleration * delta
	
	# Check if granade has reached or passed the target Y position (explode on landing)
	if global_position.y >= target_y:
		explode()
		return
	
	# Track lifetime and destroy if exceeds max
	lifetime += delta
	if lifetime >= MAX_LIFETIME:
		queue_free()
		return
	
	# Apply perspective scaling based on Y position
	var t = clamp((global_position.y - PERSPECTIVE_MIN_Y) / (PERSPECTIVE_MAX_Y - PERSPECTIVE_MIN_Y), 0.0, 1.0)
	var new_scale = lerp(PERSPECTIVE_MIN_SCALE, PERSPECTIVE_MAX_SCALE, t)
	scale = Vector2(new_scale, new_scale)
	
	# Spin the granade as it flies
	sprite.rotation += 10.0 * delta

func _on_area_shape_entered(area_rid: RID, area: Area2D, area_shape_index: int, local_shape_index: int) -> void:
	# Explode on contact with enemy
	print("[Granade] Contact with area: ", area.name, " has take_damage: ", area.has_method("take_damage"))
	if area.has_method("take_damage"):
		explode()

func explode():
	print("[Granade] Exploding at position: ", global_position)
	
	# Don't explode twice
	if not is_inside_tree():
		print("[Granade] Already exploded or freed!")
		return
	
	# Verify explosion area exists
	if not explosion_radius_area or not is_instance_valid(explosion_radius_area):
		print("[Granade] ERROR: explosion_radius_area is invalid!")
		create_explosion_effect()
		play_explosion_sound()
		queue_free()
		return
	
	# Enable explosion radius detection to find enemies
	# Collision mask (256) is already set
	explosion_radius_area.monitoring = true
	
	print("[Granade] Explosion radius monitoring enabled, waiting for physics frames...")
	
	# Wait for physics to process explosion area overlaps
	await get_tree().create_timer(0.05).timeout
	
	# Check if still valid after await
	if not is_inside_tree():
		print("[Granade] Freed during await!")
		return
	
	# Get all overlapping areas (enemy hurtboxes)
	var overlapping_areas = explosion_radius_area.get_overlapping_areas()
	var damage = get_damage()
	var radius = get_explosion_radius()
	
	print("[Granade] Found ", overlapping_areas.size(), " overlapping areas")
	print("[Granade] Damage: ", damage, ", Radius: ", radius)
	
	for area in overlapping_areas:
		print("[Granade] Checking area: ", area.name, " (type: ", area.get_class(), ") has take_damage: ", area.has_method("take_damage"))
		if area.has_method("take_damage"):
			# Calculate distance for damage falloff
			var distance = global_position.distance_to(area.global_position)
			
			# Apply damage with falloff (full damage at center, 50% at edge)
			var damage_multiplier = lerp(1.0, 0.5, distance / radius)
			var actual_damage = damage * damage_multiplier
			
			# Calculate knockback direction
			var knockback_direction = (area.global_position - global_position).normalized()
			var knockback_amount = 500.0  # Base knockback for explosions
			
			print("[Granade] Applying ", actual_damage, " damage to ", area.name, " at distance ", distance, " with knockback ", knockback_amount)
			area.take_damage(actual_damage, knockback_direction, knockback_amount)
	
	# Create explosion visual effect
	create_explosion_effect()
	
	# Play explosion sound
	play_explosion_sound()
	
	# Destroy the granade
	queue_free()

func create_explosion_effect():
	# Create particle effect for explosion
	var particles = CPUParticles2D.new()
	particles.global_position = global_position
	particles.emitting = true
	particles.one_shot = true
	particles.amount = 200
	particles.lifetime = 0.5
	particles.explosiveness = 1.0
	particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	particles.emission_sphere_radius = get_explosion_radius()
	
	# Orange/red colors for explosion with fade out
	var gradient = Gradient.new()
	gradient.add_point(0.0, Color(1.0, 0.6, 0.0, 1.0))      # Orange - fully opaque
	gradient.add_point(0.5, Color(1.0, 0.3, 0.0, 1.0))      # Red-orange - fully opaque
	gradient.add_point(0.6, Color(0.8, 0.2, 0.0, 1.0))      # Start fade at 60% lifetime
	gradient.add_point(1.0, Color(0.3, 0.0, 0.0, 0.0))      # Dark red - fully transparent
	particles.color_ramp = gradient
	
	# Particle physics
	particles.direction = Vector2(0, -1)
	particles.spread = 180
	particles.initial_velocity_min = 200
	particles.initial_velocity_max = 400
	particles.gravity = Vector2(0, 300)
	particles.scale_amount_min = 10.0
	particles.scale_amount_max = 25.0
	
	# Add to scene tree (not as child so it persists after granade is destroyed)
	get_tree().current_scene.add_child(particles)
	
	# Clean up particles after they finish
	await get_tree().create_timer(particles.lifetime).timeout
	if is_instance_valid(particles):
		particles.queue_free()

func play_explosion_sound():
	# Create temporary audio player for explosion sound
	var audio_player = AudioStreamPlayer2D.new()
	audio_player.global_position = global_position
	
	# You'll need to add an explosion sound file - for now we'll use a placeholder
	# audio_player.stream = preload("res://assets/audio/sfx/explosion.mp3")
	
	audio_player.pitch_scale = randf_range(0.9, 1.1)
	audio_player.volume_db = randf_range(-2.0, 2.0)
	
	# Add to scene tree (not as child so it persists)
	get_tree().current_scene.add_child(audio_player)
	
	# Play and clean up
	audio_player.play()
	await audio_player.finished
	if is_instance_valid(audio_player):
		audio_player.queue_free()
