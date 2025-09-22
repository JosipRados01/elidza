# Base weapon class - provides common functionality for all weapons
class_name BaseWeapon
extends Node2D

@export var weapon_name: String = "base_weapon"
@export var base_damage: float = 20.0
@export var base_cooldown: float = 1.0

# Reference points for positioning and effects
@export var fire_point: Node2D
@export var orientation_point: Node2D
@export var muzzle_flash: CPUParticles2D

var cooldown_timer := 0.0
var is_equipped := false

func _ready():
	setup_weapon()

# Virtual method - override in child classes
func setup_weapon():
	pass

# Virtual method - override in child classes  
func attack():
	pass

# Common cooldown logic
func can_attack() -> bool:
	return cooldown_timer <= 0.0

func start_cooldown():
	cooldown_timer = get_effective_cooldown()

func get_effective_cooldown() -> float:
	return base_cooldown / GameData.player_stats.reload_speed

func get_effective_damage() -> float:
	return base_damage

# Common effect methods
func show_muzzle_flash():
	if muzzle_flash:
		muzzle_flash.emitting = true

func play_sound(sound_node: AudioStreamPlayer2D):
	if sound_node:
		sound_node.pitch_scale = randf_range(0.95, 1.05)
		sound_node.volume_db = randf_range(-2.0, 0.0)
		sound_node.play()

func _process(delta):
	cooldown_timer -= delta
