
class_name MeleeWeapon
extends BaseWeapon

@export var hitbox_area: Area2D
@export var hitbox_collision: CollisionShape2D
@export var sfx_hit: AudioStreamPlayer2D

func _ready():
	super._ready()
	if hitbox_area:
		hitbox_area.connect("area_entered", Callable(self, "_on_hitbox_area_entered"))

func setup_weapon():
	super.setup_weapon()
	if not hitbox_area:
		hitbox_area = $HitBox
	if not hitbox_collision:
		hitbox_collision = $HitBox/HitBoxCollision
	if not sfx_hit:
		sfx_hit = $sfx_hit1

func _on_hitbox_area_entered(area: Area2D):
	var enemy = area.get_parent()
	if enemy and enemy.has_method("take_damage"):
		on_hit(enemy)

func on_hit(enemy):
	play_sound(sfx_hit)
	
	var damage = get_effective_damage()
	var knockback_direction = (enemy.global_position - global_position).normalized()
	var knockback_amount = get_effective_knockback()
	
	enemy.take_damage(damage, knockback_direction, knockback_amount)

func get_effective_damage() -> float:
	return GameData.player_stats.melee_damage

func get_effective_knockback() -> float:
	return GameData.player_stats.melee_knockback

func enable_hitbox():
	if hitbox_collision:
		hitbox_collision.disabled = false

func disable_hitbox():
	if hitbox_collision:
		hitbox_collision.disabled = true

# Override attack for melee weapons - triggered by animation
func attack():
	# Melee attacks are triggered by player animation system
	# The hitbox enabling/disabling is handled by animation frames
	pass
