extends Camera2D

@onready var player = get_node("/root/Game/Player")  # Prilagodi ako treba

# Pravougaona granica za kretanje kamere
var follow_limits := Rect2(Vector2(-2070, 0), Vector2(8200, 700))

# Koliko da miš utiče na kameru (0.0 - samo igrač, 1.0 - samo miš)
var mouse_influence := 0.2

func _process(delta):
	if not player:
		return

	# Dobij world poziciju miša iz screen pozicije
	var mouse_position = get_viewport().get_mouse_position()
	var world_mouse_position = get_viewport().get_canvas_transform().affine_inverse() * mouse_position


	# Računamo ciljnu poziciju između igrača i miša
	var target_position = player.global_position.lerp(world_mouse_position, mouse_influence)

	# Ograničimo kameru unutar zadanih granica
	target_position.x = clamp(target_position.x, follow_limits.position.x, follow_limits.position.x + follow_limits.size.x)
	target_position.y = clamp(target_position.y, follow_limits.position.y, follow_limits.position.y + follow_limits.size.y)

	# Postavimo poziciju kamere
	global_position = target_position
