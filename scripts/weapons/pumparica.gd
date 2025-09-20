extends Node2D

@export var bullet_scene: PackedScene
@export var fire_point: Node2D
@export var orientation_point: Node2D
@export var cooldown := 0.9

var cooldown_timer := 0.0

func _ready():
	if bullet_scene == null:
		bullet_scene = preload("res://scenes/weapons/metak.tscn")
	fire_point = %FirePoint
	orientation_point = %OrientationPoint
	

func _process(delta):
	cooldown_timer -= delta
	if Input.is_action_pressed("attack") and cooldown_timer <= 0:
		shoot()
		cooldown_timer = cooldown / GameData.player_stats.reload_speed


func shoot():
	var bullet_count = 4
	var spread_angle_deg = 15  # Max angle variation (degrees)
	var speed_variation = 0.2  # +/-20% speed variation

	var base_direction = fire_point.global_position - orientation_point.global_position
	var base_angle = base_direction.angle()

	for i in bullet_count:
		var bullet = bullet_scene.instantiate()
		get_tree().current_scene.add_child(bullet)

		bullet.global_position = fire_point.global_position

		# Add random spread in degrees, convert to radians
		var spread = deg_to_rad(randf_range(-spread_angle_deg, spread_angle_deg))
		var direction = base_direction.rotated(spread).normalized()

		# Apply random speed multiplier (e.g., 0.8x to 1.2x)
		var speed_multiplier = randf_range(1.0 - speed_variation, 1.0 + speed_variation)

		# Set bullet direction and velocity
		bullet.direction = direction
		bullet.speed *= speed_multiplier  # Assumes bullet has a `speed` variable

		# Set bullet rotation to match its new direction
		bullet.rotation = direction.angle()
