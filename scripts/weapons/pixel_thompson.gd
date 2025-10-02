class_name PixelThompson
extends RangedWeapon

func setup_weapon():
	super.setup_weapon()
	weapon_name = "pixel_thompson"
	base_damage = 16
	base_cooldown = 0.12
	burst_size = 1  # Single shots, but very fast
	burst_interval = 0.0  # Not used for single shots
	spread_angle_degrees = 6.0
	
	# Thompson specific upgrade stats - high rate of fire weapon
	damage_per_level = 4.5  # Lower damage per level but compensated by high fire rate
	
	# Set up bullet scene - using big bullets like AK
	bullet_scene = preload("res://scenes/weapons/pixel_bullet_big.tscn")
	
	# Set up reference points
	fire_point = %FirePoint
	orientation_point = %OrientationPoint
	muzzle_flash = %MuzzleFlash


func attack():
	show_muzzle_flash()
	super.attack()

# 10-level upgrade system for Thompson (Machine Gun)
func on_level_up():
	match weapon_level:
		2:
			base_cooldown *= 0.95  # 5% faster - gradual improvement
			print("Thompson: Smoother action!")
		3:
			base_cooldown *= 0.9   # 10% faster total
			spread_angle_degrees *= 0.9  # Slightly better control
			print("Thompson: Improved barrel!")
		4:
			base_cooldown *= 0.9   # Even faster
			print("Thompson: Enhanced mechanism!")
		5:
			# Start dual-stream firing
			bullets_per_shot = 2
			spread_angle_degrees = 8.0
			base_cooldown *= 0.85
			print("Thompson: Dual-barrel mode activated!")
		6:
			base_cooldown *= 0.9   # Faster dual shots
			spread_angle_degrees *= 0.8  # Better dual control
			print("Thompson: Precision dual-fire!")
		7:
			base_cooldown *= 0.85  # Significant speed boost
			print("Thompson: War-time configuration!")
		8:
			# Triple stream
			bullets_per_shot = 3
			spread_angle_degrees = 12.0
			print("Thompson: Triple-threat capability!")
		9:
			base_cooldown *= 0.8   # Very fast now
			spread_angle_degrees *= 0.7  # Better spread control
			print("Thompson: Gangster-level firepower!")
		10:
			# Ultimate machine gun
			base_cooldown *= 0.75  # Maximum speed
			bullets_per_shot = 4
			spread_angle_degrees = 16.0
			print("Thompson: LEGENDARY TOMMY GUN ACHIEVED!")
