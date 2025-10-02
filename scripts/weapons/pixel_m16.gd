class_name PixelM16
extends RangedWeapon

func setup_weapon():
	super.setup_weapon()
	weapon_name = "pixel_m16"
	base_damage = 18
	base_cooldown = 0.35
	burst_size = 2
	burst_interval = 0.06
	spread_angle_degrees = 2.0
	
	# M16 specific upgrade stats - precision rifle with burst fire
	damage_per_level = 7.0  # Higher damage per level for precision weapon
	
	#Set up bullet scene
	bullet_scene = preload("res://scenes/weapons/pixel_bullet.tscn")
	
	# Set up reference points
	fire_point = %FirePoint
	orientation_point = %OrientationPoint
	muzzle_flash = %MuzzleFlash

func attack():
	show_muzzle_flash()
	super.attack()

# 10-level upgrade system for M16 (Precision Burst Rifle)
func on_level_up():
	match weapon_level:
		2:
			spread_angle_degrees *= 0.8  # Better accuracy
			print("M16: Improved barrel rifling!")
		3:
			burst_interval *= 0.9  # Faster burst
			base_cooldown *= 0.95  # Slightly faster overall
			print("M16: Enhanced firing mechanism!")
		4:
			burst_size = 3  # 3-round burst
			print("M16: Military 3-round burst!")
		5:
			spread_angle_degrees *= 0.7  # Much better accuracy
			base_cooldown *= 0.9  # Faster reload
			print("M16: Precision optics mounted!")
		6:
			burst_interval *= 0.8  # Much faster burst
			print("M16: Advanced trigger group!")
		7:
			burst_size = 4  # 4-round burst
			base_cooldown *= 0.85  # Faster cycling
			print("M16: Extended burst capacity!")
		8:
			spread_angle_degrees *= 0.6  # Sniper-like accuracy
			burst_interval *= 0.75  # Very fast burst
			print("M16: Marksman configuration!")
		9:
			burst_size = 5  # 5-round burst
			base_cooldown *= 0.8  # Very fast overall
			print("M16: Squad automatic weapon mode!")
		10:
			# Ultimate precision weapon
			spread_angle_degrees *= 0.5  # Maximum accuracy
			burst_size = 6  # 6-round burst
			burst_interval *= 0.7  # Fastest burst
			base_cooldown *= 0.75  # Maximum speed
			print("M16: LEGENDARY MILITARY RIFLE ACHIEVED!")
