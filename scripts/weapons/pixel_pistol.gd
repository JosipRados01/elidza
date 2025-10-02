extends RangedWeapon

func setup_weapon():
	super.setup_weapon()
	weapon_name = "pixel_pistol"
	base_cooldown = 0.8
	base_damage = 25.0
	
	# Pixel pistol specific upgrade stats
	damage_per_level = 8.0  # More damage per level than default
	
	# Use pixel bullet instead of regular metak
	bullet_scene = preload("res://scenes/weapons/pixel_bullet.tscn")
	
	# Set up reference points
	fire_point = %FirePoint
	orientation_point = %OrientationPoint
	muzzle_flash = %MuzzleFlash

func attack():
	show_muzzle_flash()
	super.attack()

# 10-level upgrade system for Pixel Pistol
func on_level_up():
	match weapon_level:
		2:
			base_cooldown *= 0.9  # 10% faster firing
			print("Pixel Pistol: Firing speed increased!")
		3:
			base_cooldown *= 0.9  # Additional speed boost
			print("Pixel Pistol: Enhanced firing rate!")
		4:
			# Double shot unlocked
			bullets_per_shot = 2
			spread_angle_degrees = 8.0
			print("Pixel Pistol: Double shot unlocked!")
		5:
			base_cooldown *= 0.85  # Significant speed increase
			print("Pixel Pistol: Rapid fire capability!")
		6:
			spread_angle_degrees *= 0.7  # Better accuracy for double shot
			print("Pixel Pistol: Improved dual-shot accuracy!")
		7:
			base_cooldown *= 0.85  # Even faster
			print("Pixel Pistol: Combat veteran speed!")
		8:
			bullets_per_shot = 3  # Triple shot
			spread_angle_degrees = 12.0
			print("Pixel Pistol: Triple shot mastery!")
		9:
			base_cooldown *= 0.8  # Near maximum speed
			spread_angle_degrees *= 0.8  # Better control
			print("Pixel Pistol: Elite marksman level!")
		10:
			# Ultimate level
			base_cooldown *= 0.75  # Maximum speed
			bullets_per_shot = 4  # Quad shot
			spread_angle_degrees = 15.0
			print("Pixel Pistol: LEGENDARY SIDEARM ACHIEVED!")
