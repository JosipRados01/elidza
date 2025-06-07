extends Marker2D


func enable_childs_hitbox():
	if get_child_count() > 0:
		var weapon = get_child(0)
		weapon.enable_hitbox()

func disable_childs_hitbox():
	if get_child_count() > 0:
		var weapon = get_child(0)
		weapon.disable_hitbox()
