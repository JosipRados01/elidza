extends Control


func start_new_run():
	GameData.reset_run_data()
	get_tree().change_scene_to_file("res://scenes/levels/Game.tscn")


func _on_start_new_run_pressed() -> void:
	start_new_run()

func refresh_labels():
	# Update health
	var health = %Health
	health.text = "Max health: " + str(GameData.player_stats.health)
	
	# Update movement speed
	var speed = %MovementSpeed
	speed.text = "Movement speed: " + str(GameData.player_stats.movement_speed)
	
	# Update melee damage
	var melee_damage = %MeleeDamage
	melee_damage.text = "Melee damage: " + str(GameData.player_stats.melee_damage)

	# Update ranged damage
	var ranged_damage = %RangedDamage
	ranged_damage.text = "Ranged damage: " + str(GameData.player_stats.ranged_damage)

	# Update current melee weapon
	var melee_weapon = %MeleeWeapon
	var melee_tiers = ["Knife", "Hammer", "Shovel"]
	var melee_index = GameData.upgrades.melee_weapon_tier
	melee_weapon.text = "Melee weapon " + melee_tiers[clamp(melee_index, 0, melee_tiers.size() - 1)]

	# Update current ranged weapon
	var ranged_weapon = %RangedWeapon
	var ranged_tiers = ["Slingshot", "Gun", "Auto Rifle", "Shotgun"]
	var ranged_index = GameData.upgrades.ranged_weapon_tier
	ranged_weapon.text = "Ranged weapon " + ranged_tiers[clamp(ranged_index, 0, ranged_tiers.size() - 1)]
	
	# Update current ranged weapon
	var moneys = %Money
	moneys.text = "Money: " + str(GameData.currency)
	
	


func _ready() -> void:
	GameData.apply_upgrades()
	refresh_labels()


func _on_upgrade_health_pressed() -> void:
	GameData.upgrade_max_hp()
	GameData.apply_upgrades()
	refresh_labels()


func _on_upgrade_ranged_pressed() -> void:
	GameData.upgrade_ranged_weapon_level()
	GameData.apply_upgrades()
	refresh_labels()


func _on_upgrade_melee_pressed() -> void:
	GameData.upgrade_melee_weapon_level()
	GameData.apply_upgrades()
	refresh_labels()


func _on_upgrade_movement_speed_pressed() -> void:
	GameData.upgrade_movement_speed()
	GameData.apply_upgrades()
	refresh_labels()
