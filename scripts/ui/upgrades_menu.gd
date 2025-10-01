extends Control

var card_pool
var current_category = ""

# Color scheme for different card types
var category_colors = {
	"player_upgrades": Color(0.2, 0.8, 0.3),    # Green
	"tarik_upgrades": Color(0.8, 0.3, 0.8),     # Purple  
	"new_weapons": Color(0.8, 0.4, 0.2)         # Orange
}

func start_new_run():
	GameData.reset_run_data()
	get_tree().change_scene_to_file("res://scenes/levels/Game.tscn")

func _on_start_new_run_pressed() -> void:
	start_new_run()

func refresh_money_display():
	var money_label = %Money
	money_label.text = "Money: " + str(GameData.currency)

func get_category_color(category: String) -> Color:
	return category_colors.get(category, Color.WHITE)

func create_card_display(card: Dictionary, category: String, is_unlocked: bool = false) -> Control:
	var card_container = VBoxContainer.new()
	card_container.custom_minimum_size.y = 100
	
	# Main card panel with colored background
	var card_panel = Panel.new()
	var color = get_category_color(category)
	if not is_unlocked:
		color = color.darkened(0.4)  # Darker for locked cards
	
	# Create StyleBoxFlat for colored background
	var style_box = StyleBoxFlat.new()
	style_box.bg_color = color
	style_box.corner_radius_top_left = 8
	style_box.corner_radius_top_right = 8
	style_box.corner_radius_bottom_left = 8
	style_box.corner_radius_bottom_right = 8
	style_box.content_margin_left = 10
	style_box.content_margin_right = 10
	style_box.content_margin_top = 8
	style_box.content_margin_bottom = 8
	card_panel.add_theme_stylebox_override("panel", style_box)
	
	var inner_container = HBoxContainer.new()
	inner_container.add_theme_constant_override("separation", 15)
	
	# Card info section
	var card_info = VBoxContainer.new()
	card_info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	
	var name_label = Label.new()
	name_label.text = card.name
	name_label.add_theme_font_size_override("font_size", 22)
	name_label.add_theme_color_override("font_color", Color.WHITE)
	
	var desc_label = Label.new()
	desc_label.text = card.description
	desc_label.add_theme_font_size_override("font_size", 16)
	desc_label.add_theme_color_override("font_color", Color.LIGHT_GRAY)
	desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc_label.custom_minimum_size.x = 200
	
	card_info.add_child(name_label)
	card_info.add_child(desc_label)
	
	inner_container.add_child(card_info)
	
	# Action section (buy button or status)
	if not is_unlocked:
		var buy_button = Button.new()
		buy_button.text = "Unlock\n" + str(card.cost) + " coins"
		buy_button.add_theme_font_size_override("font_size", 18)
		buy_button.custom_minimum_size = Vector2(120, 60)
		
		# Connect button to unlock function
		buy_button.pressed.connect(_on_buy_card_pressed.bind(category, card.id, card.cost))
		
		# Check if player can afford it
		if GameData.currency < card.cost:
			buy_button.disabled = true
			buy_button.text = "Need\n" + str(card.cost) + " coins"
		
		inner_container.add_child(buy_button)
	else:
		var status_label = Label.new()
		status_label.text = "UNLOCKED"
		status_label.add_theme_font_size_override("font_size", 16)
		status_label.add_theme_color_override("font_color", Color.YELLOW)
		status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		status_label.custom_minimum_size = Vector2(120, 60)
		inner_container.add_child(status_label)
	
	card_panel.add_child(inner_container)
	card_container.add_child(card_panel)
	
	# Add some spacing
	var spacer = Control.new()
	spacer.custom_minimum_size.y = 10
	card_container.add_child(spacer)
	
	return card_container

func show_cards_for_category(category: String):
	current_category = category
	var card_list = %CardList
	var unlocked_list = %UnlockedCardList
	
	# Update current category display
	var category_label = %CurrentCategory
	var category_name = ""
	match category:
		"player_upgrades":
			category_name = "Player Upgrades"
		"tarik_upgrades":
			category_name = "Tarik Upgrades"
		"new_weapons":
			category_name = "New Weapons"
	category_label.text = "Current: " + category_name
	
	print("Showing cards for category: ", category)  # Debug
	
	# Clear existing cards
	for child in card_list.get_children():
		child.queue_free()
	for child in unlocked_list.get_children():
		child.queue_free()
	
	# Get cards for this category
	var cards = card_pool.get_cards_by_category(category)
	print("Found ", cards.size(), " cards in category")  # Debug
	
	# Show locked cards (available to purchase)
	var locked_count = 0
	for card in cards:
		if not GameData.is_card_unlocked(category, card.id):
			var card_display = create_card_display(card, category, false)
			card_list.add_child(card_display)
			locked_count += 1
	
	if locked_count == 0:
		var no_cards_label = Label.new()
		no_cards_label.text = "All cards in this category are unlocked!"
		no_cards_label.add_theme_font_size_override("font_size", 20)
		no_cards_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		card_list.add_child(no_cards_label)
	
	# Show unlocked cards
	var unlocked_count = 0
	for card in cards:
		if GameData.is_card_unlocked(category, card.id):
			var card_display = create_card_display(card, category, true)
			unlocked_list.add_child(card_display)
			unlocked_count += 1
	
	if unlocked_count == 0:
		var no_unlocked_label = Label.new()
		no_unlocked_label.text = "No cards unlocked in this category yet."
		no_unlocked_label.add_theme_font_size_override("font_size", 20)
		no_unlocked_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		unlocked_list.add_child(no_unlocked_label)

func _on_buy_card_pressed(category: String, card_id: String, cost: int):
	print("Trying to buy card: ", card_id, " for ", cost, " coins")  # Debug
	if GameData.unlock_card(category, card_id, cost):
		print("Card unlocked successfully!")  # Debug
		refresh_money_display()
		show_cards_for_category(current_category)  # Refresh the display
	else:
		print("Failed to unlock card - insufficient funds")  # Debug

func _ready() -> void:
	print("UpgradesMenu ready")  # Debug
	
	# Initialize card pool
	var CardPoolScript = preload("res://scripts/systems/cardPool.gd")
	card_pool = CardPoolScript.new()
	
	refresh_money_display()
	# Show player upgrades by default
	show_cards_for_category("player_upgrades")
	update_category_buttons()

func update_category_buttons():
	# Update button appearance to show current category with tab-like styling
	var player_btn = %PlayerUpgrades
	var tarik_btn = %TarikUpgrades  
	var weapons_btn = %NewWeapons
	
	# Create tab-like styling
	var active_style = StyleBoxFlat.new()
	active_style.bg_color = Color.LIGHT_GRAY
	active_style.corner_radius_top_left = 8
	active_style.corner_radius_top_right = 8
	active_style.corner_radius_bottom_left = 0
	active_style.corner_radius_bottom_right = 0
	active_style.border_width_bottom = 3
	active_style.border_color = Color.YELLOW
	
	var inactive_style = StyleBoxFlat.new()
	inactive_style.bg_color = Color.DIM_GRAY
	inactive_style.corner_radius_top_left = 8
	inactive_style.corner_radius_top_right = 8
	inactive_style.corner_radius_bottom_left = 0
	inactive_style.corner_radius_bottom_right = 0
	
	# Reset all buttons to inactive
	player_btn.add_theme_stylebox_override("normal", inactive_style)
	tarik_btn.add_theme_stylebox_override("normal", inactive_style)
	weapons_btn.add_theme_stylebox_override("normal", inactive_style)
	
	player_btn.add_theme_color_override("font_color", Color.LIGHT_GRAY)
	tarik_btn.add_theme_color_override("font_color", Color.LIGHT_GRAY)
	weapons_btn.add_theme_color_override("font_color", Color.LIGHT_GRAY)
	
	# Highlight current category button
	match current_category:
		"player_upgrades":
			player_btn.add_theme_stylebox_override("normal", active_style)
			player_btn.add_theme_color_override("font_color", Color.BLACK)
		"tarik_upgrades":
			tarik_btn.add_theme_stylebox_override("normal", active_style)
			tarik_btn.add_theme_color_override("font_color", Color.BLACK)
		"new_weapons":
			weapons_btn.add_theme_stylebox_override("normal", active_style)
			weapons_btn.add_theme_color_override("font_color", Color.BLACK)

func _on_player_upgrades_pressed() -> void:
	print("Player upgrades button pressed")  # Debug
	show_cards_for_category("player_upgrades")
	update_category_buttons()

func _on_tarik_upgrades_pressed() -> void:
	print("Tarik upgrades button pressed")  # Debug
	show_cards_for_category("tarik_upgrades")
	update_category_buttons()

func _on_new_weapons_pressed() -> void:
	print("New weapons button pressed")  # Debug
	show_cards_for_category("new_weapons")
	update_category_buttons()
