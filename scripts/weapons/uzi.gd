extends RangedWeapon

func setup_weapon():
	super.setup_weapon()
	weapon_name = "uzi"
	base_cooldown = 1.3
	burst_size = 9
	burst_interval = 0.07
	spread_angle_degrees = 5.0
	speed_variation = 0.1
	
	# Set up reference points
	fire_point = %FirePoint
	orientation_point = %OrientationPoint  
	muzzle_flash = %muzzleFlash
	
