extends Area2D

@export var speed: float = 900  # Slightly slower than pistol bullets
var direction := Vector2.ZERO

@onready var trail = $Trail

func _ready():
	# Join bullet group for easy cleanup
	add_to_group("bullets")
	connect("area_shape_entered", Callable(self, "_on_area_shape_entered"))

func set_direction(new_direction: Vector2):
	direction = new_direction

func _physics_process(delta):
	# Shotgun pellets use consistent speed multiplier
	var weapon_speed_multiplier = 1.8
	position += direction * speed * GameData.player_stats.bullet_speed * delta * weapon_speed_multiplier

func _on_area_shape_entered(area_rid: RID, area: Area2D, area_shape_index: int, local_shape_index: int) -> void:
	if area.has_method("take_damage"):
		var damage = GameData.player_stats.ranged_damage
		var knockback_direction = -direction.normalized()
		var knockback_amount = GameData.player_stats.ranged_knockback
		area.take_damage(damage, knockback_direction, knockback_amount)
	
	# Stop trail emission before destroying
	if trail:
		trail.emitting = false
	
	queue_free()
