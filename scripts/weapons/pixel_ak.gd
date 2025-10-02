class_name PixelAK
extends RangedWeapon

func setup_weapon():
	super.setup_weapon()
	weapon_name = "pixel_ak"
	base_damage = 22
	base_cooldown = 0.6
	burst_size = 3
	burst_interval = 0.08
	spread_angle_degrees = 3.0
	
	# Pixel AK specific upgrade stats
	damage_per_level = 6.0  # Good damage scaling for automatic weapon
	
	#Set up bullet scene
	bullet_scene = preload("res://scenes/weapons/pixel_bullet_big.tscn")
	
	# Set up reference points
	fire_point = %FirePoint
	orientation_point = %OrientationPoint
	muzzle_flash = %MuzzleFlash

func attack():
	show_muzzle_flash()
	super.attack()

# 10-level upgrade system for Pixel AK
func on_level_up():
	match weapon_level:
		2:
			base_cooldown *= 0.92  # 8% faster firing
			print("Pixel AK: Improved firing rate!")
		3:
			burst_size = 4  # +1 bullet per burst
			print("Pixel AK: Extended burst fire!")
		4:
			base_cooldown *= 0.9  # Another speed boost
			burst_interval *= 0.9  # Faster burst
			print("Pixel AK: Enhanced burst speed!")
		5:
			spread_angle_degrees *= 0.8  # Better accuracy
			print("Pixel AK: Improved accuracy!")
		6:
			burst_size = 5  # +1 more bullet per burst
			print("Pixel AK: Maximum burst capacity!")
		7:
			base_cooldown *= 0.85  # Significant speed increase
			print("Pixel AK: Combat veteran rate of fire!")
		8:
			burst_interval *= 0.8  # Much faster burst
			spread_angle_degrees *= 0.7  # Even better accuracy
			print("Pixel AK: Elite operator modifications!")
		9:
			burst_size = 6  # Maximum bullets per burst
			base_cooldown *= 0.8  # Near maximum speed
			print("Pixel AK: Master-crafted automatic weapon!")
		10:
			# Ultimate level - all stats maxed
			base_cooldown *= 0.75  # Maximum firing speed
			burst_interval *= 0.7  # Fastest possible burst
			spread_angle_degrees *= 0.5  # Sniper-like accuracy
			print("Pixel AK: LEGENDARY KALASHNIKOV ACHIEVED!")
