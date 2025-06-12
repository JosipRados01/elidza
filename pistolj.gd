extends Node2D

@export var bullet_scene: PackedScene
@export var fire_point: Node2D
@export var cooldown := 0.3

var cooldown_timer := 0.0

func _ready():
	if bullet_scene == null:
		bullet_scene = preload("res://metak.tscn")
	fire_point = %FirePoint

func _process(delta):
	cooldown_timer -= delta
	if Input.is_action_pressed("attack") and cooldown_timer <= 0:
		shoot()
		cooldown_timer = cooldown / GameData.player_stats.reload_speed

func shoot():
	var bullet = bullet_scene.instantiate()
	get_tree().current_scene.add_child(bullet)

	bullet.global_position = fire_point.global_position
	bullet.direction = (get_global_mouse_position() - bullet.global_position).normalized()
	
	bullet.rotation = bullet.direction.angle()  # Rotate bullet to face its direction
