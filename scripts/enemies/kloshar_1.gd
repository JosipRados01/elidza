extends Node2D

var attack_animation_playing = false

func _ready() -> void:
	$AnimationPlayer.connect("animation_finished", Callable(self, "_on_enemy_attack_finished"))


func play_walk_animation():
	%AnimationPlayer.play("run")

func play_attack_animation():
	%AnimationPlayer.play("attack")
	$sfx_attack.play()
	attack_animation_playing = true


func _on_enemy_attack_finished(anim_name):
	if anim_name == "attack":
		get_parent().is_attacking = false
		get_parent().is_retreating = true
		get_parent().retreating_time = 1
		get_parent().flank_sign = 1.0 if randf() > 0.5 else -1.0
		attack_animation_playing = false


# attack the player
func _on_enemy_hurt_box_area_entered(area: Area2D) -> void:
	var parent = area.get_parent()
	if parent.has_method("take_damage"):
		parent.take_damage(get_parent().damage)
