class_name PixelAK
extends RangedWeapon

func setup_weapon():
	weapon_name = "pixel_ak"
	base_damage = 22
	base_cooldown = 0.6
	burst_size = 3
	burst_interval = 0.08
	spread_angle_degrees = 3.0
	
	#Set up bullet scene
	bullet_scene = preload("res://scenes/weapons/pixel_bullet_big.tscn")
	
	# Set up reference points
	fire_point = %FirePoint
	orientation_point = %OrientationPoint
	muzzle_flash = %MuzzleFlash
