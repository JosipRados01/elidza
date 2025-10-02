extends RangedWeapon

func setup_weapon():
	super.setup_weapon()
	weapon_name = "pixel_shotgun"
	base_cooldown = 1.2
	base_damage = 18.0  # Lower per pellet, but multiple pellets
	bullets_per_shot = 5  # Shotgun fires 5 pellets
	spread_angle_degrees = 15.0  # Wide spread
	speed_variation = 0.15  # Some pellet speed variation
	
	# Shotgun specific upgrade stats - focuses on pellet damage
	damage_per_level = 5.0  # Good damage per level, multiplied by pellet count
	
	# Use pixel pellet (bigger bullets for shotgun)
	bullet_scene = preload("res://scenes/weapons/pixel_pellet.tscn")
	
	# Set up reference points
	fire_point = %FirePoint
	orientation_point = %OrientationPoint
	muzzle_flash = %MuzzleFlash

func attack():
	show_muzzle_flash()
	super.attack()

# 10-level upgrade system for Pixel Shotgun (Close-Range Powerhouse)
func on_level_up():
	match weapon_level:
		2:
			bullets_per_shot = 6  # +1 pellet (5→6)
			print("Pixel Shotgun: Improved shell loading!")
		3:
			bullets_per_shot = 7  # +1 pellet (6→7)
			base_cooldown *= 0.9  # 10% faster pump
			print("Pixel Shotgun: Extended shell capacity!")
		4:
			bullets_per_shot = 8  # +1 pellet (7→8)
			speed_variation *= 0.8  # More consistent pellet speed
			print("Pixel Shotgun: Enhanced barrel choke!")
		5:
			bullets_per_shot = 9  # +1 pellet (8→9)
			base_cooldown *= 0.85  # Faster cycling
			spread_angle_degrees *= 0.9  # Slightly tighter spread
			print("Pixel Shotgun: Tactical reload system!")
		6:
			bullets_per_shot = 11  # +2 pellets (9→11)
			spread_angle_degrees *= 0.8  # Better spread control
			print("Pixel Shotgun: Military-grade double shells!")
		7:
			bullets_per_shot = 13  # +2 pellets (11→13)
			base_cooldown *= 0.8  # Much faster now
			speed_variation *= 0.7  # Very consistent pellets
			print("Pixel Shotgun: Combat shotgun conversion!")
		8:
			bullets_per_shot = 15  # +2 pellets (13→15)
			spread_angle_degrees *= 0.85  # Balanced spread
			print("Pixel Shotgun: Magnum shell capacity!")
		9:
			bullets_per_shot = 17  # +2 pellets (15→17)
			base_cooldown *= 0.8  # Very fast cycling
			print("Pixel Shotgun: Devastator configuration!")
		10:
			bullets_per_shot = 19  # +2 pellets (17→19)
			base_cooldown *= 0.75  # Maximum speed
			spread_angle_degrees *= 0.9  # Controlled devastation
			speed_variation *= 0.5  # Perfect consistency
			print("Pixel Shotgun: LEGENDARY DESTROYER ACHIEVED!")
