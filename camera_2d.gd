extends Camera2D

@onready var player = get_node("/root/Game/Player")  # Adjust path as needed

# Define a rectangular limit region (in global coordinates)
var follow_limits := Rect2(Vector2(1000, -220), Vector2(2500, 1280))  # position + size

func _process(delta):
	if not player:
		return

	# Clamp the camera's target position to within the allowed bounds
	var target_position = player.global_position
	target_position.x = clamp(target_position.x, follow_limits.position.x, follow_limits.position.x + follow_limits.size.x)
	target_position.y = clamp(target_position.y, follow_limits.position.y, follow_limits.position.y + follow_limits.size.y)

	# Set the camera's target (Camera2D handles smoothing automatically)
	global_position = target_position
