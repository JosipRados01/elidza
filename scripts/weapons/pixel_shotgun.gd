extends RangedWeapon

func setup_weapon():
	super.setup_weapon()
	weapon_name = "pixel_shotgun"
	base_cooldown = 1.2
	base_damage = 18.0  # Lower per pellet, but multiple pellets
	bullets_per_shot = 5  # Shotgun fires 5 pellets
	spread_angle_degrees = 15.0  # Wide spread
	speed_variation = 0.15  # Some pellet speed variation
	
	# Use pixel pellet (bigger bullets for shotgun)
	bullet_scene = preload("res://scenes/weapons/pixel_pellet.tscn")
	
	# Set up reference points
	fire_point = %FirePoint
	orientation_point = %OrientationPoint
	muzzle_flash = %MuzzleFlash

func attack():
	show_muzzle_flash()
	super.attack()
