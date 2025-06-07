extends Node2D

var attack_animation_playing = false

func play_walk_animation():
	%AnimationPlayer.play("run")

func play_attack_animation():
	%AnimationPlayer.play("run_attack")
	attack_animation_playing = true

#attack the player
func _on_enemy_hurt_box_body_entered(body: Node2D):
	if body.has_method("take_damage"):
		body.take_damage(get_parent().damage)
