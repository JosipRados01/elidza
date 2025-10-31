class_name RangedWeapon
extends BaseWeapon

@export var bullet_scene: PackedScene
@export var bullets_per_shot: int = 1
@export var spread_angle_degrees: float = 0.0
@export var burst_size: int = 1
@export var burst_interval: float = 0.1
@export var speed_variation: float = 0.0

# Set to true if this weapon is controlled by the player, false for AI companions
@export var is_player_controlled: bool = true

var is_bursting := false
var burst_shots_left := 0
var burst_timer: Timer

func _ready():
	super._ready()
	if bullet_scene == null:
		bullet_scene = preload("res://scenes/weapons/metak.tscn")
	
	# Setup burst timer
	burst_timer = Timer.new()
	# Ensure burst_interval is always positive (minimum 0.01 seconds)
	burst_timer.wait_time = max(burst_interval, 0.01)
	burst_timer.one_shot = false
	burst_timer.timeout.connect(_on_burst_timer_timeout)
	add_child(burst_timer)

func _process(delta):
	super._process(delta)
	# Only respond to input if this weapon is player-controlled
	if is_player_controlled and Input.is_action_pressed("attack") and can_attack() and not is_bursting:
		attack()

func attack():
	if burst_size > 1:
		start_burst()
	else:
		shoot()
		start_cooldown()

func start_burst():
	is_bursting = true
	burst_shots_left = burst_size
	start_cooldown()
	# Ensure burst_interval is always positive and reasonable (minimum 0.01 seconds)
	burst_timer.wait_time = max(burst_interval, 0.01)
	burst_timer.start()
	show_muzzle_flash()

func _on_burst_timer_timeout():
	if burst_shots_left > 0:
		shoot()
		burst_shots_left -= 1
	else:
		burst_timer.stop()
		is_bursting = false
		if muzzle_flash:
			muzzle_flash.emitting = false

func shoot():
	for i in range(bullets_per_shot):
		create_bullet(i)

func create_bullet(bullet_index: int = 0):
	var bullet = bullet_scene.instantiate()
	get_tree().current_scene.add_child(bullet)
	
	var spawn_pos = fire_point.global_position if fire_point else global_position
	bullet.global_position = spawn_pos
	
	var direction = get_bullet_direction(bullet_index)
	
	# Use set_direction method if bullet has it (for trail effects), otherwise use direct assignment
	if bullet.has_method("set_direction"):
		bullet.set_direction(direction)
	else:
		bullet.direction = direction
	
	bullet.rotation = direction.angle()
	
	# Apply speed variation if specified
	if speed_variation > 0.0:
		var speed_multiplier = randf_range(1.0 - speed_variation, 1.0 + speed_variation)
		bullet.speed *= speed_multiplier

func get_bullet_direction(bullet_index: int = 0) -> Vector2:
	if not orientation_point:
		push_error("RangedWeapon '%s' is missing orientation_point reference!" % weapon_name)
		return Vector2.RIGHT  # Fallback direction
	
	var base_direction = (fire_point.global_position - orientation_point.global_position).normalized()
	
	# Apply spread for multiple bullets or burst weapons
	if spread_angle_degrees > 0.0:
		var spread_rad = deg_to_rad(randf_range(-spread_angle_degrees, spread_angle_degrees))
		base_direction = base_direction.rotated(spread_rad)
	
	return base_direction

func get_effective_damage() -> float:
	return GameData.player_stats.ranged_damage
