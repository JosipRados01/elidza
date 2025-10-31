extends Control

var card_choices = []
var card_pool = null # set by LevelUpManager.setup
var selection_mode := "level_up" # "level_up" or "chest"
signal selection_done(selection_index, card_id)


# Font size constants for consistent typography (matching upgrades_menu.gd)
const FONT_SMALL = 20        # Card descriptions, secondary info
const FONT_REGULAR = 22      # Card titles, status labels  
const FONT_MEDIUM = 24       # Tab buttons (matches theme default)
const FONT_LARGE = 26        # Section headers
const FONT_XLARGE = 28       # Action buttons, important text  
const FONT_DISPLAY = 30      # Money display, prominent info

# Helper function to apply consistent font sizing
func apply_font_size(node: Control, size_constant: int):
	node.add_theme_font_size_override("font_size", size_constant)

@onready var _heal_button = null

func _ready():
	# Apply custom styling to all buttons
	var button_container = $CenterContainer/Panel/MarginContainer/CardButtons
	
	# Style card buttons
	for i in range(3):
		var button = button_container.get_child(i)
		if button is Button:
			setup_button_style(button)
	
	# Style heal button
	_heal_button = button_container.get_node("HealSkipButton")
	if _heal_button:
		setup_button_style(_heal_button)
		apply_font_size(_heal_button, FONT_MEDIUM)

func setup_button_style(button: Button):
	# Create StyleBoxFlat for normal state with transparency and border
	var style_normal = StyleBoxFlat.new()
	style_normal.bg_color = Color(0.15, 0.15, 0.2, 0.6)  # Semi-transparent dark
	style_normal.border_width_left = 2
	style_normal.border_width_top = 2
	style_normal.border_width_right = 2
	style_normal.border_width_bottom = 2
	style_normal.border_color = Color(0.4, 0.4, 0.5, 0.8)  # Subtle border
	style_normal.corner_radius_top_left = 8
	style_normal.corner_radius_top_right = 8
	style_normal.corner_radius_bottom_left = 8
	style_normal.corner_radius_bottom_right = 8
	style_normal.content_margin_left = 15
	style_normal.content_margin_right = 15
	style_normal.content_margin_top = 10
	style_normal.content_margin_bottom = 10
	
	# Create StyleBoxFlat for hover state - brighter and more opaque
	var style_hover = StyleBoxFlat.new()
	style_hover.bg_color = Color(0.2, 0.25, 0.3, 0.9)  # More opaque and brighter
	style_hover.border_width_left = 2
	style_hover.border_width_top = 2
	style_hover.border_width_right = 2
	style_hover.border_width_bottom = 2
	style_hover.border_color = Color(0.5, 0.6, 0.7, 1.0)  # Brighter border
	style_hover.corner_radius_top_left = 8
	style_hover.corner_radius_top_right = 8
	style_hover.corner_radius_bottom_left = 8
	style_hover.corner_radius_bottom_right = 8
	style_hover.content_margin_left = 15
	style_hover.content_margin_right = 15
	style_hover.content_margin_top = 10
	style_hover.content_margin_bottom = 10
	
	# Create StyleBoxFlat for pressed state
	var style_pressed = StyleBoxFlat.new()
	style_pressed.bg_color = Color(0.25, 0.3, 0.35, 1.0)  # Fully opaque when pressed
	style_pressed.border_width_left = 2
	style_pressed.border_width_top = 2
	style_pressed.border_width_right = 2
	style_pressed.border_width_bottom = 2
	style_pressed.border_color = Color(0.6, 0.7, 0.8, 1.0)  # Bright border
	style_pressed.corner_radius_top_left = 8
	style_pressed.corner_radius_top_right = 8
	style_pressed.corner_radius_bottom_left = 8
	style_pressed.corner_radius_bottom_right = 8
	style_pressed.content_margin_left = 15
	style_pressed.content_margin_right = 15
	style_pressed.content_margin_top = 10
	style_pressed.content_margin_bottom = 10
	
	button.add_theme_stylebox_override("normal", style_normal)
	button.add_theme_stylebox_override("hover", style_hover)
	button.add_theme_stylebox_override("pressed", style_pressed)

func show_level_up(cards: Array, mode: String = "level_up"):
	card_choices = cards
	selection_mode = mode
	print("[LevelUpUI:show_level_up] ===== SHOWING LEVEL UP UI =====")
	print("[LevelUpUI:show_level_up] Mode: ", mode, ", Cards count: ", cards.size())
	
	var button_container = $CenterContainer/Panel/MarginContainer/CardButtons
	for i in range(3):
		var button = button_container.get_child(i)
		# guard when fewer than 3 choices (shouldn't normally happen)
		if i < cards.size():
			var card = cards[i]
			# Format the button text with card name and description
			# Use RichTextLabel-style formatting for better visual hierarchy
			var card_name = card.get("name", "Unknown Card")
			var card_desc = card.get("description", "")
			var card_id = card.get("id", "")
			var level_info = ""
			
			print("[LevelUpUI:show_level_up] Card ", i, ": ", card_name, " (", card_id, ")")
			print("[LevelUpUI:show_level_up]   Description: ", card_desc)
			print("[LevelUpUI:show_level_up]   Levelable: ", card.get("levelable", false))
			print("[LevelUpUI:show_level_up]   Level field: ", card.get("level", "N/A"))
			print("[LevelUpUI:show_level_up]   Max level: ", card.get("max_level", "N/A"))
			
			# Show level info for levelable cards in level-up mode
			# BUT: Skip for weapon upgrades since they already have level info in description
			if mode == "level_up" and card.get("levelable", false):
				# Check if this is a weapon upgrade card (they handle their own level display)
				if card_id != "upgrade_current_weapon" and card_id != "upgrade_tarik_weapon":
					var current_level = card.get("level", 0)
					var max_level = card.get("max_level", 1)
					level_info = " [Level " + str(current_level + 1) + "/" + str(max_level) + "]"
					print("[LevelUpUI:show_level_up]   Adding level info: ", level_info)
			
			var display_text = card_name + level_info + "\n" + card_desc
			button.text = display_text
			print("[LevelUpUI:show_level_up]   Button text: ", display_text)
			button.show()
		else:
			button.hide()
	print("[LevelUpUI:show_level_up] ===== UI UPDATE COMPLETE =====")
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
		print("[LevelUpUI:select_card] ERROR: Invalid index ", index, " (only ", card_choices.size(), " cards available)")
		return
	var selection = card_choices[index]
	var card_id = selection.get("id", "<no-id>")
	var card_name = selection.get("name", "<no-name>")
	var category = selection.get("category", "<no-category>")
	print("[LevelUpUI:select_card] ===== CARD SELECTED =====")
	print("[LevelUpUI:select_card] Index: ", index)
	print("[LevelUpUI:select_card] Card: ", card_name, " (", card_id, ")")
	print("[LevelUpUI:select_card] Category: ", category)
	print("[LevelUpUI:select_card] Mode: ", selection_mode)
	
	# Use CardPool to apply the selection so run bookkeeping is done
	if selection_mode == "chest" and card_pool != null and card_pool.has_method("apply_chest_selection"):
		print("[LevelUpUI:select_card] Calling CardPool.apply_chest_selection")
		card_pool.apply_chest_selection(selection)
	elif selection_mode == "level_up" and card_pool != null and card_pool.has_method("apply_levelup_selection"):
		print("[LevelUpUI:select_card] Calling CardPool.apply_levelup_selection")
		card_pool.apply_levelup_selection(selection)
	else:
		# Fallback: call the card's apply directly if present
		print("[LevelUpUI:select_card] Using fallback: calling apply function directly")
		if selection.has("apply") and selection["apply"] is Callable:
			print("[LevelUpUI:select_card] Calling card's apply function")
			selection["apply"].call()
		else:
			print("[LevelUpUI:select_card] ERROR: No apply function found!")
	
	print("[LevelUpUI:select_card] ===== SELECTION COMPLETE =====")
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
