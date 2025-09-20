extends Node

@onready var LevelUpUI = preload("res://scenes/ui/level_up.tscn")
@onready var CardPool = preload("res://scripts/systems/cardPool.gd").new()

var level_up_ui = null  # Now this is created in setup

func setup(uiLayer):
	print("level up set up")
	if uiLayer:
		level_up_ui = LevelUpUI.instantiate()
		uiLayer.add_child(level_up_ui)
		level_up_ui.hide()
	else:
		push_error("Camera2D not found during setup!")

func trigger_level_up():
	if level_up_ui:
		var cards = CardPool.get_random_cards(3)
		level_up_ui.show_level_up(cards)
	else:
		push_error("LevelUp UI not initialized before trigger!")
