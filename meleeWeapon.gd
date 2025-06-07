
# Weapon.gd
extends Node2D

#signal hit_enemy(enemy_node: Node, damage: float)


func _on_hitbox_area_entered(body) -> void:
	on_hit(body)


func on_hit(enemy):
	$sfx_hit1.pitch_scale = randf_range(0.8, 1.1)
	$sfx_hit1.play()
	var damage = GameData.player_stats.melee_damage
	var knockback_ammount = GameData.player_stats.melee_knockback
	if enemy.has_method("take_damage"):
		
		enemy.take_damage(damage, enemy.global_position.direction_to(global_position), knockback_ammount)
	#emit_signal("hit_enemy", enemy, damage)

@onready var hitbox = $HitBox/HitBoxCollision
func _ready() -> void:
	$HitBox.connect("area_entered", Callable(self, "_on_hitbox_area_entered"))

#@onready var debug_rect = %is_disabled  # ColorRect for visualizing hitbox



#func _ready() -> void:
	#debug_rect.visible = false  # or .hide() if preferred

func enable_hitbox():
	hitbox.disabled = false
	#debug_rect.visible = true  # or .show()

func disable_hitbox():
	hitbox.disabled = true
	#debug_rect.visible = false  # or .hide()
