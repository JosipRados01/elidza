extends Node

@onready var enemy_parent = $'/root/Game' # Point to where you want enemies added

var wave_number = 1
var wave_points = 0
var wave_time = 30.0
var active_enemies = []

var wave_timer: Timer

var enemy_defs = {
	"klosar": {
		"cost": 5,
		"weight": 40,
		"scene": preload("res://scenes/enemies/Neprijatelj.tscn")
	},
	"dasher": {
		"cost": 10,
		"weight": 40,
		"scene": preload("res://scenes/enemies/dasher_neprijatelj.tscn")
	}
}

func _ready():
	randomize()
	
	# Setup timer
	wave_timer = Timer.new()
	wave_timer.one_shot = true
	wave_timer.wait_time = wave_time
	wave_timer.connect("timeout", Callable(self, "_on_wave_timer_timeout"))
	add_child(wave_timer)

	start_wave()

func start_wave():
	print("Starting Wave %s" % wave_number)
	wave_points = 20 + wave_number * 10
	active_enemies.clear()
	spawn_enemies_for_wave()
	wave_timer.start()

func spawn_enemies_for_wave():
	var points_remaining = wave_points
	
	while points_remaining > 0:
		var type = choose_enemy_type()
		var def = enemy_defs[type]
		
		if def.cost > points_remaining:
			break
		
		points_remaining -= def.cost
		
		var enemy = def.scene.instantiate()
		enemy.global_position = get_random_spawn_point()
		
		enemy.connect("enemy_died", Callable(self, "_on_enemy_died"))
		
		enemy_parent.add_child.call_deferred(enemy)
		active_enemies.append(enemy)

func choose_enemy_type() -> String:
	var total_weight = 0
	for def in enemy_defs.values():
		total_weight += def.weight
	
	var rand = randi() % total_weight
	var cumulative = 0
	
	for name in enemy_defs.keys():
		cumulative += enemy_defs[name].weight
		if rand < cumulative:
			return name
	return "klosar"  # Fallback

func get_random_spawn_point() -> Vector2:
	%SpawnPath.progress_ratio = randf()
	return %SpawnPath.global_position


func _on_enemy_died(enemy):
	active_enemies.erase(enemy)
	if active_enemies.size() == 0 and wave_timer.time_left > 0:
		end_wave()

func _on_wave_timer_timeout():
	end_wave()

func end_wave():
	print("Wave %s complete!" % wave_number)
	wave_number += 1
	start_wave()
