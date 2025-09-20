extends RangedWeapon

func setup_weapon():
	super.setup_weapon()
	weapon_name = "pixel_pistol"
	base_cooldown = 0.8
	base_damage = 25.0
	
	# Use pixel bullet instead of regular metak
	bullet_scene = preload("res://scenes/weapons/pixel_bullet.tscn")
	
	# Set up reference points
	fire_point = %FirePoint
	orientation_point = %OrientationPoint
	muzzle_flash = %MuzzleFlash

func attack():
	show_muzzle_flash()
	super.attack()
