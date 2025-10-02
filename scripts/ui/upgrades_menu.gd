extends Control

var card_pool
var current_category = ""

# Font size constants for consistent typography
const FONT_SMALL = 20        # Card descriptions, secondary info
const FONT_REGULAR = 22      # Card titles, status labels  
const FONT_MEDIUM = 24       # Tab buttons (matches theme default)
const FONT_LARGE = 26        # Section headers
const FONT_XLARGE = 28       # Action buttons, important text  
const FONT_DISPLAY = 30      # Money display, prominent info

# Helper function to apply consistent font sizing
func apply_font_size(node: Control, size_constant: int):
	node.add_theme_font_size_override("font_size", size_constant)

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

func create_card_display(card_data: Dictionary, category: String, is_unlocked: bool = false) -> Control:
	var card_container = HBoxContainer.new()
	card_container.custom_minimum_size.y = 80  # Increased height for description
	
	# Left side: Card info (name + description)
	var info_container = VBoxContainer.new()
	info_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	
	var name_label = Label.new()
	name_label.text = card_data.name
	apply_font_size(name_label, FONT_REGULAR)  # Use regular font for card names
	info_container.add_child(name_label)
	
	var desc_label = Label.new()
	desc_label.text = card_data.description
	desc_label.modulate = Color(0.8, 0.8, 0.8)  # Slightly dimmed for description
	apply_font_size(desc_label, FONT_SMALL)  # Use small font for descriptions
	desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_container.add_child(desc_label)
	
	card_container.add_child(info_container)
	
	if not is_unlocked:
		# Add buy button for locked cards
		var buy_button = Button.new()
		buy_button.text = str(card_data.cost) + " KM"
		buy_button.custom_minimum_size.x = 120
		buy_button.pressed.connect(_on_buy_card_pressed.bind(category, card_data.id, card_data.cost))
		card_container.add_child(buy_button)
	else:
		# Add status label for unlocked cards
		var status_label = Label.new()
		status_label.text = "UNLOCKED"
		status_label.modulate = Color.GREEN
		apply_font_size(status_label, FONT_SMALL)
		card_container.add_child(status_label)
	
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
		no_cards_label.add_theme_font_size_override("font_size", FONT_SMALL)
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
		no_unlocked_label.add_theme_font_size_override("font_size", FONT_SMALL)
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
	
	# Apply consistent font sizing
	apply_consistent_font_sizes()
	
	refresh_money_display()
	# Show player upgrades by default
	show_cards_for_category("player_upgrades")
	update_category_buttons()

func apply_consistent_font_sizes():
	# Apply font sizes using our constants instead of magic numbers
	# Section headers use FONT_LARGE (26)
	var shop_label = get_node("MainContainer/CardSectionPanel/CardSection/HBoxContainer/CardShop/ShopLabel")
	var unlocked_label = get_node("MainContainer/CardSectionPanel/CardSection/HBoxContainer/UnlockedCards/UnlockedLabel")
	apply_font_size(shop_label, FONT_LARGE)
	apply_font_size(unlocked_label, FONT_LARGE)
	
	# Current category uses FONT_LARGE (26)  
	apply_font_size(%CurrentCategory, FONT_LARGE)
	
	# Money display uses FONT_DISPLAY (30)
	apply_font_size(%Money, FONT_DISPLAY)
	
	# Start button uses FONT_XLARGE (28)
	apply_font_size(%StartNewRun, FONT_XLARGE)

func update_category_buttons():
	# Simple highlight for active category using modulation
	var player_btn = %PlayerUpgrades
	var tarik_btn = %TarikUpgrades  
	var weapons_btn = %NewWeapons
	
	# Reset all buttons
	player_btn.modulate = Color(0.8, 0.8, 0.8)
	tarik_btn.modulate = Color(0.8, 0.8, 0.8)
	weapons_btn.modulate = Color(0.8, 0.8, 0.8)
	
	# Highlight current category button
	match current_category:
		"player_upgrades":
			player_btn.modulate = Color.WHITE
		"tarik_upgrades":
			tarik_btn.modulate = Color.WHITE
		"new_weapons":
			weapons_btn.modulate = Color.WHITE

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
