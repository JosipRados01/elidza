class_name PixelM16
extends RangedWeapon

func setup_weapon():
	weapon_name = "pixel_m16"
	base_damage = 18
	base_cooldown = 0.35
	burst_size = 2
	burst_interval = 0.06
	spread_angle_degrees = 2.0
	
	#Set up bullet scene
	bullet_scene = preload("res://scenes/weapons/pixel_bullet.tscn")
	
	# Set up reference points
	fire_point = %FirePoint
	orientation_point = %OrientationPoint
	muzzle_flash = %MuzzleFlash
