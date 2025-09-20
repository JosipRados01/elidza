extends RangedWeapon

func setup_weapon():
	super.setup_weapon()
	weapon_name = "pumparica"
	base_cooldown = 0.9
	bullets_per_shot = 4
	spread_angle_degrees = 15.0
	speed_variation = 0.2
	
	# Set up reference points
	fire_point = %FirePoint
	orientation_point = %OrientationPoint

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
