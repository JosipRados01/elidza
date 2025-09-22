extends Area2D

@export var speed: float = 1000
var direction := Vector2.ZERO

func _ready():
	# Join bullet group for easy cleanup
	add_to_group("bullets")
	connect("area_shape_entered", Callable(self, "_on_area_shape_entered"))

func _physics_process(delta):
	var weapon_speed_multiplier
	if GameData.player_stats.current_ranged_weapon == "pracka":
		weapon_speed_multiplier = 1
	else:
		weapon_speed_multiplier = 2
	position += direction * speed * GameData.player_stats.bullet_speed * delta * weapon_speed_multiplier


func _on_area_shape_entered(area_rid: RID, area: Area2D, area_shape_index: int, local_shape_index: int) -> void:
	if area.has_method("take_damage"):
		var damage = GameData.player_stats.ranged_damage
		var knockback_direction = -direction.normalized()
		var knockback_ammount = GameData.player_stats.ranged_knockback
		area.take_damage(damage, knockback_direction, knockback_ammount)
	queue_free()
