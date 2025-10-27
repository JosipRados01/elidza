# Base weapon class - provides common functionality for all weapons
class_name BaseWeapon
extends Node2D

@export var weapon_name: String = "base_weapon"
@export var base_damage: float = 20.0
@export var base_cooldown: float = 1.0

# Weapon level system
var weapon_level: int = 1
var damage_per_level: float = 5.0  # Default damage increase per level

# Reference points for positioning and effects
@export var fire_point: Node2D
@export var orientation_point: Node2D
@export var muzzle_flash: CPUParticles2D

var cooldown_timer := 0.0
var is_equipped := false

func _ready():
	setup_weapon()
	# Load weapon level from GameData if it exists
	load_weapon_level()

# Load saved weapon level from GameData
func load_weapon_level():
	if GameData and GameData.has_method("get_weapon_level"):
		weapon_level = GameData.get_weapon_level(weapon_name)
		print("[BaseWeapon] Loaded ", weapon_name, " at level ", weapon_level)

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
	return base_damage + (weapon_level - 1) * damage_per_level

# Weapon upgrade system
func levelUp():
	weapon_level += 1
	print(weapon_name + " upgraded to level " + str(weapon_level))
	# Save the new level to GameData so it persists across weapon swaps
	if GameData and GameData.has_method("set_weapon_level"):
		GameData.set_weapon_level(weapon_name, weapon_level)
	# Virtual method - override in child classes for special level effects
	on_level_up()

# Set weapon to a specific level (used when swapping weapons)
func set_to_level(target_level: int):
	# Apply all level-ups from current level to target level
	while weapon_level < target_level and weapon_level < 10:
		levelUp()

# Virtual method - override in child classes for special effects on level up
func on_level_up():
	pass

func get_weapon_level() -> int:
	return weapon_level

func get_next_level_damage() -> float:
	return base_damage + weapon_level * damage_per_level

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
