extends Area2D

func take_damage(damage, knockback_direction, knockback_ammount):
	var parent = get_parent()
	if parent.has_method("take_damage"):
		parent.take_damage(damage, knockback_direction, knockback_ammount)
