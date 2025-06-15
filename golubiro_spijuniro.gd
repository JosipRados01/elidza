extends Node2D

@export var move_speed: float = 100.0
@export var decision_interval: float = 2.0  # seconds between behavior changes

var is_walking = false
var direction = 1  # 1 = right, -1 = left
var rng = RandomNumberGenerator.new()

func _ready():
	rng.randomize()
	_make_new_decision()

	# Set up timer to randomly change behavior
	var timer = Timer.new()
	timer.name = "DecisionTimer"
	timer.wait_time = decision_interval
	timer.one_shot = false
	timer.autostart = true
	add_child(timer)
	timer.timeout.connect(_on_decision_timer_timeout)


func _process(delta):
	if is_walking:
		position.x += direction * move_speed * delta

	# Set current animation name
	var anim = "walk" if is_walking else "idle"

	# If animation has changed, play it and randomize speed
	if $AnimationPlayer.current_animation != anim:
		$AnimationPlayer.play(anim)
		if anim == "walk":
			$AnimationPlayer.speed_scale = randf_range(2.3, 2.7)
		else:
			$AnimationPlayer.speed_scale = randf_range(0.9, 1.1)

	# Flip entire pigeon horizontally
	scale.x = abs(scale.x) * direction


func _on_decision_timer_timeout():
	_make_new_decision()

func _make_new_decision():
	is_walking = rng.randf() < 0.5
	direction = -1 if rng.randf() < 0.5 else 1
