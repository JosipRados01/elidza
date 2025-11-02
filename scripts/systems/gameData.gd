extends Node

var currency = 100000
# this holds info on what level things are. When upgrading only the level here is increased. 
# The ammounts are calculated by applyUpgrades
var upgrades = {
	"max_hp": 0,
	"melee_weapon_tier": 0,  # 0 = Knife, 1 = Hammer, 2 = Shovel
	"melee_weapon_level": 0,
	"ranged_weapon_tier": 0,
	"ranged_weapon_level": 0,
	"movement_speed_level": 0,
}

# Card unlock system - start with only pixel weapons unlocked for debugging
var unlocked_cards = {
	"player_upgrades": [],
	"tarik_upgrades": ["tarik_pixel_shotgun", "tarik_granade"],
	"new_weapons": ["pixel_shotgun"]
}

# Per-card persistent levels (key = "category:card_id")
var card_levels = {}

# Per-weapon levels within current run (key = weapon_name, value = level)
# These persist across weapon swaps in the same run but reset between runs
# Store weapon levels for both player and Tarik separately
var weapon_levels = {
	"player": {},  # Player's weapon levels
	"tarik": {}    # Tarik's weapon levels
}

var run_number = 0

# Base stats for reference (you can tweak these)
const BASE_STATS = {
	"health": 100,
	"melee_damage": 30,
	"melee_speed": 1.0,
	"melee_knockback": 800,
	"current_melee_weapon": "noz",
	"ranged_damage": 20,
	"ranged_knockback": 200,
	"reload_speed": 1.0,
	"bullet_speed": 1.0,
	"current_ranged_weapon": "pixel_thompson",
	"ema_burger_heal": 30,
	"amer_spid_duration": 12,
	"movement_speed": 100 
}


# the variable used in game and modified by applyUpgrades
var player_stats = {
	"health": null,
	"melee_damage": null,
	"melee_speed": null,
	"melee_knockback": null,
	"current_melee_weapon": null,
	"ranged_knockback": null,
	"ranged_damage": null,
	"reload_speed": null,
	"bullet_speed": null,
	"current_ranged_weapon": null,
	"ema_burger_heal": null,
	"amer_spid_duration": null,
	"movement_speed": null 
}


var BASE_RUN_DATA = {
	"klosara_ubijeno": 0,
	"dashera_ubijeno": 0,
	"valova_prosao": 0
	# owned_cards will be populated at the start of each run
	,"owned_cards": {}
}

var run_data = {
	"klosara_ubijeno": 0,
	"dashera_ubijeno": 0,
	"valova_prosao": 0
}

var player = null # a reference to the player will be stored here when initialized
var tarik = null # a reference to tarik will be stored here when initialized

func apply_upgrades():
	# Max HP: linearno +20 HP po levelu
	player_stats.health = BASE_STATS.health + (upgrades.max_hp * 20)

	# Melee weapon level
	player_stats.melee_damage = BASE_STATS.melee_damage + (upgrades.melee_weapon_level * 5)
	# Melee speed kao multiplikator, npr. +10% po levelu
	player_stats.melee_speed = BASE_STATS.melee_speed * pow(1.10, upgrades.melee_weapon_level)
	# Melee knockback linearno povećanje
	player_stats.melee_knockback = BASE_STATS.melee_knockback + (upgrades.melee_weapon_level * 100)
	player_stats.current_melee_weapon = BASE_STATS.current_melee_weapon

	# Ranged weapon level
	player_stats.ranged_damage = BASE_STATS.ranged_damage + (upgrades.ranged_weapon_level * 4)
	# Bullet speed multiplikator +5% po levelu
	player_stats.bullet_speed = BASE_STATS.bullet_speed * pow(1.05, upgrades.ranged_weapon_level)
	# Reload speed multiplikator -10% po levelu, ali klampano na minimum 0.2
	player_stats.reload_speed = BASE_STATS.reload_speed * pow(0.90, upgrades.ranged_weapon_level)
	if player_stats.reload_speed < 0.2:
		player_stats.reload_speed = 0.2  # clamp

	player_stats.ranged_knockback = BASE_STATS.ranged_knockback
	player_stats.current_ranged_weapon = BASE_STATS.current_ranged_weapon
	
	# Static vrijednosti za sad (možeš ih povezati s upgradeom kasnije)
	player_stats.ema_burger_heal = BASE_STATS.ema_burger_heal
	player_stats.amer_spid_duration = BASE_STATS.amer_spid_duration
	
	# Movement speed multiplikator, +10 po levelu (linearno)
	player_stats.movement_speed = BASE_STATS.movement_speed + (upgrades.movement_speed_level * 10)




func reset_run_data():
	run_number += 1
	apply_upgrades()
	# reset run-specific counters and owned cards
	run_data = BASE_RUN_DATA.duplicate()
	# ensure owned_cards is a fresh dict for this run
	if not run_data.has("owned_cards"):
		run_data["owned_cards"] = {}
	# reset weapon levels for new run
	weapon_levels = {
		"player": {},
		"tarik": {}
	}

func upgrade(stat: String, cost: int):
	if currency >= cost and upgrades.has(stat):
		currency -= cost
		upgrades[stat] += 1
		return true
	return false

func upgrade_max_hp():
	var cost = 100 + (upgrades.max_hp * 50)
	return upgrade("max_hp", cost)

func upgrade_melee_weapon_level():
	var cost = 150 + (upgrades.melee_weapon_level * 75)
	return upgrade("melee_weapon_level", cost)

func upgrade_ranged_weapon_level():
	var cost = 150 + (upgrades.ranged_weapon_level * 75)
	return upgrade("ranged_weapon_level", cost)

func upgrade_movement_speed():
	var cost = 120 + (upgrades.movement_speed_level * 60)
	return upgrade("movement_speed_level", cost)


# --- Run / card APIs used by CardPool ---
func grant_run_card(category: String, card_id: String) -> void:
	# Record that this card is owned for the current run
	if not ("run_data" in self):
		run_data = BASE_RUN_DATA.duplicate()
	if not ("owned_cards" in run_data):
		run_data["owned_cards"] = {}
	run_data["owned_cards"][category + ":" + card_id] = true

func add_run_card(category: String, card_id: String) -> void:
	# alias for backward compatibility
	grant_run_card(category, card_id)

func has_run_card(category: String, card_id: String) -> bool:
	if not ("run_data" in self):
		return false
	if not ("owned_cards" in run_data):
		return false
	var key = category + ":" + card_id
	return run_data["owned_cards"].has(key) and run_data["owned_cards"][key]

func get_run_cards(category: String) -> Array:
	var out = []
	if not ("run_data" in self) or not ("owned_cards" in run_data):
		return out
	for k in run_data["owned_cards"].keys():
		if k.begins_with(category + ":"):
			out.append(k.split(":")[1])
	return out

func increment_card_level(category: String, card_id: String) -> int:
	var key = category + ":" + card_id
	var current = 0
	if card_levels.has(key):
		current = int(card_levels[key])
	current += 1
	card_levels[key] = current
	return current

func get_card_level(category: String, card_id: String) -> int:
	var key = category + ":" + card_id
	if card_levels.has(key):
		return int(card_levels[key])
	return 0

# Card unlock functions
func unlock_card(category: String, card_id: String, cost: int) -> bool:
	if currency >= cost:
		currency -= cost
		if not unlocked_cards[category].has(card_id):
			unlocked_cards[category].append(card_id)
		return true
	return false

func is_card_unlocked(category: String, card_id: String) -> bool:
	return unlocked_cards[category].has(card_id)

func get_unlocked_cards_for_category(category: String) -> Array:
	return unlocked_cards[category].duplicate()

func get_all_unlocked_cards() -> Array:
	var all_cards = []
	all_cards += unlocked_cards.player_upgrades
	all_cards += unlocked_cards.tarik_upgrades  
	all_cards += unlocked_cards.new_weapons
	return all_cards


func has_unowned_unlocked_cards() -> bool:
	# Return true if there exists at least one unlocked card (in any category)
	# that is not yet owned in this run (run_data.owned_cards).
	var unlocked_keys = []
	# Build list of category:id pairs for unlocked ability cards only
	# We treat "ability" cards as player_upgrades and tarik_upgrades.
	for id in unlocked_cards.player_upgrades:
		unlocked_keys.append({"category":"player_upgrades","id":id})
	for id in unlocked_cards.tarik_upgrades:
		unlocked_keys.append({"category":"tarik_upgrades","id":id})

	if not ("run_data" in self) or not ("owned_cards" in run_data):
		# If run_data not initialized, treat as having unowned unlocked cards
		return unlocked_keys.size() > 0

	for entry in unlocked_keys:
		var key = entry.category + ":" + entry.id
		if not run_data["owned_cards"].has(key):
			return true
	return false

func reset_unlocked_cards():
	# Reset to default unlocked cards - only pixel weapons for debugging
	unlocked_cards = {
		"player_upgrades": [],
		"tarik_upgrades": ["tarik_pixel_shotgun"],
		"new_weapons": ["pixel_pistol", "pixel_shotgun"]
	}


var xp = 0
var level = 1
var xp_needed = 100

func add_xp(amount: int):
	xp += amount
	while xp >= xp_needed:
		xp -= xp_needed
		level += 1
		xp_needed = int(xp_needed * 1.2)  # exponential growth
		# Trigger a level_up event (explicit)
		LevelUpManager.trigger_level_up("level_up")

# --- Weapon Level Management ---
# Get the current level of a specific weapon (defaults to 1 if never leveled)
# owner: "player" or "tarik"
func get_weapon_level(weapon_name: String, owner: String = "player") -> int:
	# Ensure owner dictionary exists
	if not weapon_levels.has(owner):
		weapon_levels[owner] = {}
	
	if weapon_levels[owner].has(weapon_name):
		return weapon_levels[owner][weapon_name]
	return 1

# Set the level of a specific weapon
# owner: "player" or "tarik"
func set_weapon_level(weapon_name: String, level: int, owner: String = "player") -> void:
	# Ensure owner dictionary exists
	if not weapon_levels.has(owner):
		weapon_levels[owner] = {}
	
	weapon_levels[owner][weapon_name] = max(1, level)  # Ensure level is at least 1

# Increment weapon level and return new level
# owner: "player" or "tarik"
func increment_weapon_level(weapon_name: String, owner: String = "player") -> int:
	var current_level = get_weapon_level(weapon_name, owner)
	var new_level = min(current_level + 1, 10)  # Cap at level 10
	set_weapon_level(weapon_name, new_level, owner)
	return new_level
