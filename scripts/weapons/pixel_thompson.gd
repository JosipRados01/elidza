class_name PixelThompson
extends RangedWeapon

func setup_weapon():
	weapon_name = "pixel_thompson"
	base_damage = 16
	base_cooldown = 0.12
	burst_size = 1  # Single shots, but very fast
	burst_interval = 0.0  # Not used for single shots
	spread_angle_degrees = 6.0
	
	# Set up bullet scene - using big bullets like AK
	bullet_scene = preload("res://scenes/weapons/pixel_bullet_big.tscn")
	
	# Set up reference points
	fire_point = %FirePoint
	orientation_point = %OrientationPoint
	muzzle_flash = %MuzzleFlash


func attack():
	show_muzzle_flash()
	super.attack()
