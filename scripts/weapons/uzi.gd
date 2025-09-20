extends Node2D

@export var bullet_scene: PackedScene
@export var fire_point: Node2D
@export var orientation_point: Node2D
@export var cooldown := 1.3
@export var burst_size := 9
@export var burst_interval := 0.07  # Time between each bullet in burst
@export var spread_angle_deg := 5
@export var speed_variation := 0.1

var cooldown_timer := 0.0
var burst_shots_left := 0
var is_bursting := false

var burst_timer := Timer.new()

func _ready():
	if bullet_scene == null:
		bullet_scene = preload("res://scenes/weapons/metak.tscn")
	fire_point = %FirePoint
	orientation_point = %OrientationPoint

	# Set up burst timer
	burst_timer.wait_time = burst_interval
	burst_timer.one_shot = false
	burst_timer.timeout.connect(_on_burst_timer_timeout)
	add_child(burst_timer)

func _process(delta):
	cooldown_timer -= delta
	if Input.is_action_just_pressed("attack") and cooldown_timer <= 0 and not is_bursting:
		start_burst()

func start_burst():
	is_bursting = true
	burst_shots_left = burst_size
	cooldown_timer = cooldown / GameData.player_stats.reload_speed
	burst_timer.start()
	%muzzleFlash.emitting = true


func _on_burst_timer_timeout():
	if burst_shots_left > 0:
		shoot()
		burst_shots_left -= 1
	else:
		burst_timer.stop()
		is_bursting = false
		%muzzleFlash.emitting = false
		

func shoot():
	var bullet = bullet_scene.instantiate()
	get_tree().current_scene.add_child(bullet)

	bullet.global_position = fire_point.global_position

	var base_direction = fire_point.global_position - orientation_point.global_position
	var spread = deg_to_rad(randf_range(-spread_angle_deg, spread_angle_deg))
	var direction = base_direction.rotated(spread).normalized()

	var speed_multiplier = randf_range(1.0 - speed_variation, 1.0 + speed_variation)

	bullet.direction = direction
	bullet.speed *= speed_multiplier  # Assumes bullet has a `speed` variable
	bullet.rotation = direction.angle()
	
