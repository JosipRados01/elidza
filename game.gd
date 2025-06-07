extends Node2D

#func spawn_mob():
	#var kloshar = preload("res://Neprijatelj.tscn")
	#var dasher = preload("res://dasher_neprijatelj.tscn")
	#var new_mob
	#
	#var roll = randf()
#
	#if roll > 0.5:
		#new_mob = dasher.instantiate() 
	#else: 
		#new_mob = kloshar.instantiate()
	#
	#%SpawnPath.progress_ratio = randf()
	#new_mob.global_position = %SpawnPath.global_position
	#add_child(new_mob)
#
#func _on_enemy_spawn_timer_timeout() -> void:
	#spawn_mob()


func _ready():
	var uiLayer = %upgradeUiLayer
	LevelUpManager.setup(uiLayer)


func calculate_run_earnings():
	print("klosara: ", GameData.run_data.klosara_ubijeno, "dashera: ", GameData.run_data.dashera_ubijeno )
	var pare_kloshari = GameData.run_data.klosara_ubijeno * 3
	var pare_dasheri = GameData.run_data.dashera_ubijeno * 5
	var total = pare_kloshari + pare_dasheri
	print("total: ", total)
	return total

func on_player_died():
	GameData.currency += calculate_run_earnings()
	call_deferred("_change_to_upgrade_menu")

func _change_to_upgrade_menu():
	call_deferred("_deferred_scene_change")

func _deferred_scene_change():
	get_tree().change_scene_to_file("res://UpgradesMenu.tscn")

func _on_player_health_depleated() -> void:
	on_player_died()
