extends Node

signal ui_ready

@onready var LevelUpUI = preload("res://scenes/ui/level_up.tscn")
@onready var CardPool = preload("res://scripts/systems/cardPool.gd").new()

var level_up_ui = null  # Now this is created in setup

func setup(uiLayer):
	print("level up set up")
	if uiLayer:
		level_up_ui = LevelUpUI.instantiate()
		uiLayer.add_child(level_up_ui)
		# give the UI a reference to the CardPool instance so it can apply selections
		level_up_ui.card_pool = CardPool
		level_up_ui.hide()
		# Notify listeners that the UI is ready
		emit_signal("ui_ready")
	else:
		push_error("Camera2D not found during setup!")

func trigger_level_up(mode: String = "level_up"):
	# mode must be either "level_up" or "chest"
	if level_up_ui:
		var cards = CardPool.get_event_cards(3, mode)
		level_up_ui.show_level_up(cards, mode)
	else:
		push_error("LevelUp UI not initialized before trigger!")
