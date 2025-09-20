extends RangedWeapon

func setup_weapon():
	super.setup_weapon()
	weapon_name = "pistolj"
	base_cooldown = 0.6
	
	# Set up reference points
	fire_point = %FirePoint
	orientation_point = $Pistolj/OrientationPoint
	muzzle_flash = %muzzleFlash

func attack():
	show_muzzle_flash()
	super.attack()
