extends Node2D

#func spawn_mob():
	#var kloshar = preload("res://scenes/enemies/Neprijatelj.tscn")
	#var dasher = preload("res://scenes/enemies/dasher_neprijatelj.tscn")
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

const PIGEON_SCENE = preload("res://scenes/enemies/golubiro_spijuniro.tscn") 

func _ready():
	var uiLayer = %upgradeUiLayer
	LevelUpManager.setup(uiLayer)
	
	spawn_pigeons(30)
	spawn_tarik()
	

func spawn_tarik():
	var tarik_scene = preload("res://scenes/components/tarik.tscn")
	var tarik = tarik_scene.instantiate()

	var player = get_node("/root/Game/Player")
	if not player:
		print("ERROR: Player not found!")
		return
		
	var spawn_position = player.global_position + Vector2(400, 0)

	tarik.global_position = spawn_position
	get_tree().current_scene.add_child(tarik)


func spawn_pigeons(count: int) -> void:
	for i in range(count):
		var pigeon = PIGEON_SCENE.instantiate()

		# Random Y position
		var y_pos = randf_range(-100, 1300)
		var x_pos = randf_range(-2070, 8200)
		pigeon.position = Vector2(x_pos, y_pos)

		# Scale based on Y — closer to 0 is smaller, 700 is full size
		var min_scale = 0.17  # Smallest size
		var max_scale = 0.35  # Largest size
		var scale_factor = lerp(min_scale, max_scale, y_pos / 700.0)
		pigeon.scale = Vector2(scale_factor, scale_factor)

		add_child(pigeon)



func calculate_run_earnings():
	print("klosara: ", GameData.run_data.klosara_ubijeno, "dashera: ", GameData.run_data.dashera_ubijeno)
	var pare_kloshari = GameData.run_data.klosara_ubijeno * 3
	var pare_dasheri = GameData.run_data.dashera_ubijeno * 5
	var total = pare_kloshari + pare_dasheri
	print("total: ", total)
	return total * 1000

func on_player_died():
	GameData.currency += calculate_run_earnings()
	_change_to_upgrade_menu()

func _change_to_upgrade_menu():
	# Use get_tree() immediately while we know the node is still in the scene
	if get_tree():
		get_tree().call_deferred("change_scene_to_file", "res://scenes/ui/UpgradesMenu.tscn")
	else:
		push_error("Scene tree not available when trying to change scene")

func _on_player_health_depleated() -> void:
	on_player_died()
