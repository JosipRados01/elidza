extends Control

var card_choices = []
var card_pool = null # set by LevelUpManager.setup
var selection_mode := "level_up" # "level_up" or "chest"
signal selection_done(selection_index, card_id)

@onready var _heal_button = null

func _ready():
	# The Heal & Skip button is added in the scene (`scenes/ui/level_up.tscn`). Grab it if present.
	if $CenterContainer and $CenterContainer.has_node("CardButtons/HealSkipButton"):
		_heal_button = $CenterContainer.get_node("CardButtons/HealSkipButton")

func show_level_up(cards: Array, mode: String = "level_up"):
	card_choices = cards
	selection_mode = mode
	print("[LevelUpUI] show_level_up mode=", mode, " cards_count=", cards.size())
	for i in range(3):
		var button = $CenterContainer/CardButtons.get_child(i)
		# guard when fewer than 3 choices (shouldn't normally happen)
		if i < cards.size():
			button.text = str(cards[i].get("name", "")) + "\n" + str(cards[i].get("description", ""))
			button.show()
		else:
			button.hide()
	show()
	get_tree().paused = true

func _on_Card1_pressed():
	select_card(0)

func _on_Card2_pressed():
	select_card(1)

func _on_Card3_pressed():
	select_card(2)

func select_card(index: int):
	if index >= card_choices.size():
		return
	var selection = card_choices[index]
	print("[LevelUpUI] select_card index=", index, " id=", selection.get("id", "<no-id>"), " mode=", selection_mode)
	# Use CardPool to apply the selection so run bookkeeping is done
	if selection_mode == "chest" and card_pool != null and card_pool.has_method("apply_chest_selection"):
		card_pool.apply_chest_selection(selection)
	elif selection_mode == "level_up" and card_pool != null and card_pool.has_method("apply_levelup_selection"):
		card_pool.apply_levelup_selection(selection)
	else:
		# Fallback: call the card's apply directly if present
		if selection.has("apply") and selection["apply"] is Callable:
			selection["apply"].call()
	# emit a debug signal so external objects (chest) can react reliably
	emit_signal("selection_done", index, selection.get("id", ""))

	hide()
	get_tree().paused = false

func _on_HealSkip_pressed() -> void:
	# Heal the player for 50 HP (clamped to their max). Acts as an always-available fallback option.
	if GameData and GameData.player:
		var player = GameData.player
		# player has 'health' and 'max_health' properties
		if player.has_method("max_health"):
			# unlikely, but prefer explicit methods
			pass
		var heal_amount = 50
		if player.health != null and player.max_health != null:
			player.health = min(player.health + heal_amount, player.max_health)
			# update UI bar if present
			if player.has_node("PlayerHealthBar"):
				player.get_node("PlayerHealthBar").value = player.health
		else:
			# fallback: try GameData.player_stats
			if "player_stats" in GameData and GameData.player_stats.has("health"):
				GameData.player_stats["health"] = GameData.player_stats["health"] + heal_amount

	# Emit selection_done so chests react and close properly; use special id 'heal_skip'
	emit_signal("selection_done", -1, "heal_skip")
	hide()
	get_tree().paused = false
