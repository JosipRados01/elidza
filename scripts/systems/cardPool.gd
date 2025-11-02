extends Node

# Cards organized by categories
# New fields:
#   "acquisition": "level_up" | "chest" | "both"  -- where the card can appear
#   "levelable": bool                              -- whether the ability can be leveled
#   "max_level": int                                -- maximum upgrade level (1 = no upgrades)
var player_upgrade_cards = [
	{
		"id": "max_hp",
		"name": "Ćevap S Vezom",
		"description": "Increase max HP by 20.",
		"apply": healthUp,
		"cost": 50,
		"acquisition": "both",
		"levelable": true,
		"max_level": 10
	},
	{
		"id": "reload_speed",
		"name": "Municija Iz Šverca",
		"description": "Reload 10% faster.",
		"apply": reloadUp,
		"cost": 75,
		"acquisition": "both",
		"levelable": true,
		"max_level": 10
	},
	{
		"id": "melee_boost",
		"name": "Baščaršijska Oštrica",
		"description": "Melee damage +5.",
		"apply": meleeUp,
		"cost": 80,
		"acquisition": "both",
		"levelable": true,
		"max_level": 8
	},
	{
		"id": "melee_speed",
		"name": "Mlati K'o Komšija",
		"description": "Melee attack speed +10%.",
		"apply": meleeSpeedUp,
		"cost": 90,
		"acquisition": "both",
		"levelable": true,
		"max_level": 8
	},
	{
		"id": "melee_knockback",
		"name": "Šaka K'o Cigla",
		"description": "Melee knockback +50.",
		"apply": meleeKnockbackUp,
		"cost": 60,
		"acquisition": "both",
		"levelable": true,
		"max_level": 6
	},
	{
		"id": "ranged_damage",
		"name": "Metak Iz Tuzle",
		"description": "Ranged damage +10.",
		"apply": rangedDamageUp,
		"cost": 85,
		"acquisition": "both",
		"levelable": true,
		"max_level": 10
	},
	{
		"id": "ranged_knockback",
		"name": "Pucaj petarde",
		"description": "Ranged knockback +200.",
		"apply": rangedKnockbackUp,
		"cost": 70,
		"acquisition": "both",
		"levelable": true,
		"max_level": 6
	},
	{
		"id": "bullet_speed",
		"name": "Brzi Ko Prijava na Birou",
		"description": "Bullet speed +10%.",
		"apply": bulletSpeedUp,
		"cost": 65,
		"acquisition": "both",
		"levelable": true,
		"max_level": 8
	},
	{
		"id": "stari_noz",
		"name": "Stari Nož",
		"description": "Melee damage +10, ali -5% speed.",
		"apply": stariNoz,
		"cost": 95,
		"acquisition": "both",
		"levelable": true,
		"max_level": 5
	},
	{
		"id": "penzionerski_refleksi",
		"name": "Penzionerski Refleksi",
		"description": "Reload speed -10%, health +30.",
		"apply": penzionerskiRefleksi,
		"cost": 110,
		"acquisition": "both",
		"levelable": true,
		"max_level": 5
	},
	{
		"id": "turski_metak",
		"name": "Turski Metak",
		"description": "Bullet speed +20%, knockback -100.",
		"apply": turskiMetak,
		"cost": 100,
		"acquisition": "both",
		"levelable": true,
		"max_level": 5
	},
	{
		"id": "letva_pionirska",
		"name": "Letva iz Pionirske",
		"description": "Melee knockback +500.",
		"apply": letvaPionirska,
		"cost": 120,
		"acquisition": "both",
		"levelable": true,
		"max_level": 5
	},
	{
		"id": "sloboda_narodu",
		"name": "Sloboda Narodu",
		"description": "Max HP +50.",
		"apply": slobodaNarodu,
		"cost": 130,
		"acquisition": "both",
		"levelable": true,
		"max_level": 5
	},
	{
		"id": "sejtanova_municija",
		"name": "Šejtanova Municija",
		"description": "Ranged damage +15%, reload 15% sporiji.",
		"apply": sejtanovaMunicija,
		"cost": 140,
		"acquisition": "both",
		"levelable": true,
		"max_level": 6
	}
]

var tarik_upgrade_cards = [
	# Tarik stat upgrades (level_up) and Tarik weapon equips (chest)
	{
		"id": "tarik_speed",
		"name": "Brži Tarik",
		"description": "Tarik se kreće 20% brže.",
		"apply": tarikSpeedUp,
		"cost": 90,
		"acquisition": "both",
		"levelable": true,
		"max_level": 6
	},
	{
		"id": "tarik_damage",
		"name": "Jači Tarik", 
		"description": "Tarik čini 15% više štete.",
		"apply": tarikDamageUp,
		"cost": 110,
		"acquisition": "both",
		"levelable": true,
		"max_level": 8
	},
	# Tarik granade ability - appears in chests, can be leveled via level-ups
	{
		"id": "tarik_granade",
		"name": "Tarikova Granata",
		"description": "Tarik baca granate na neprijatelje - eksplozivna područna šteta!",
		"apply": tarikEquipGranade,
		"cost": 150,
		"acquisition": "both",
		"levelable": true,
		"max_level": 10
	},
	# Tarik weapon equips are chest-only (unlock then can be leveled via Tarik weapon upgrade card)
	{
		"id": "tarik_pixel_pistol",
		"name": "Tarik Pixel Pištolj",
		"description": "Tarik nosi pixel pištolj - brže pucanje od osnovnog oružja.",
		"apply": tarikEquipPixelPistol,
		"cost": 110,
		"acquisition": "chest",
		"levelable": false,
		"max_level": 1
	},
	{
		"id": "tarik_pixel_shotgun",
		"name": "Tarik Pixel Pumparica",
		"description": "Tarik nosi pixel pumparicu - rastura neprijatelje iz blizine.",
		"apply": tarikEquipPixelShotgun,
		"cost": 140,
		"acquisition": "chest",
		"levelable": false,
		"max_level": 1
	},
	{
		"id": "tarik_pixel_ak",
		"name": "Tarik Pixel Kalašnikov",
		"description": "Tarik nosi pixel AK-47 - stabilno automatsko oružje.",
		"apply": tarikEquipPixelAK,
		"cost": 130,
		"acquisition": "chest",
		"levelable": false,
		"max_level": 1
	},
	{
		"id": "tarik_m16",
		"name": "Tarik NATO Standard",
		"description": "Tarik nosi M16 - precizno pucanje na daljinu.",
		"apply": tarikEquipM16,
		"cost": 160,
		"acquisition": "chest",
		"levelable": false,
		"max_level": 1
	},
	{
		"id": "tarik_thompson",
		"name": "Tarik Chicago Style",
		"description": "Tarik nosi Thompson - klasična automatska puška.",
		"apply": tarikEquipThompson,
		"cost": 150,
		"acquisition": "chest",
		"levelable": false,
		"max_level": 1
	}
]

var weapon_cards = [
	# Weapon swap cards = chest acquisition (they grant the weapon or swap it)
	{
		"id": "letva",
		"name": "Udri ga letvom",
		"description": "Promjeni blisko oruzje na letvu",
		"apply": swapMeleeToLetva,
		"cost": 100,
		"acquisition": "chest",
		"levelable": false,
		"max_level": 1
	},
	{
		"id": "noz",
		"name": "Ne raspravljaj se s njim izbodi ga",
		"description": "Promjeni blisko oruzje na noz",
		"apply": swapMeleeToNoz,
		"cost": 80,
		"acquisition": "chest",
		"levelable": false,
		"max_level": 1
	},
	{
		"id": "pixel_shotgun",
		"name": "Pixel Pumparica",
		"description": "Digitalna pumparica s rasponom",
		"apply": swapRangedToPixelShotgun,
		"cost": 150,
		"acquisition": "chest",
		"levelable": false,
		"max_level": 1
	},
	{
		"id": "pixel_ak",
		"name": "Pixel AK-47",
		"description": "Automatska puška s rafalom od 3 metka",
		"apply": swapRangedToPixelAK,
		"cost": 180,
		"acquisition": "chest",
		"levelable": false,
		"max_level": 1
	},
	{
		"id": "pixel_m16",
		"name": "Pixel M16",
		"description": "Precizna puška s rafalom od 2 metka",
		"apply": swapRangedToPixelM16,
		"cost": 170,
		"acquisition": "chest",
		"levelable": false,
		"max_level": 1
	},
	{
		"id": "pixel_thompson",
		"name": "Pixel Thompson",
		"description": "Automatski mitraljez za kontinuiranu paljbu",
		"apply": swapRangedToPixelThompson,
		"cost": 200,
		"acquisition": "chest",
		"levelable": false,
		"max_level": 1
	},
	{
		"id": "pracka",
		"name": "E reko STAE",
		"description": "Promjeni dalekometno oruzje na pracku",
		"apply": swapRangedToPracka,
		"cost": 120,
		"acquisition": "chest",
		"levelable": false,
		"max_level": 1
	},
	{
		"id": "pixel_pistol",
		"name": "Pixel Pištolj",
		"description": "Moderan digitalni pištolj",
		"apply": swapRangedToPixelPistol,
		"cost": 110,
		"acquisition": "chest",
		"levelable": false,
		"max_level": 1
	},
	{
		"id": "pistolj",
		"name": "Piu Piu",
		"description": "Promjeni dalekometno oruzje na pistolj",
		"apply": swapRangedToPistolj,
		"cost": 90,
		"acquisition": "chest",
		"levelable": false,
		"max_level": 1
	},
	{
		"id": "pumparica",
		"name": "Raspad sistema",
		"description": "Promjeni dalekometno oruzje na pumparicu",
		"apply": swapRangedToPumparica,
		"cost": 130,
		"acquisition": "chest",
		"levelable": false,
		"max_level": 1
	},
	{
		"id": "uzi",
		"name": "Mali guzi vert",
		"description": "Promjeni dalekometno oruzje na uzi",
		"apply": swapRangedToUzi,
		"cost": 140,
		"acquisition": "chest",
		"levelable": false,
		"max_level": 1
	}
]

# Combined cards for backward compatibility - only unlocked cards will be available
var cards = []

# Toggle for treating every-other level-up as a chest (temporary behaviour).
# Use get_event_cards(..., mode="chest"/"level_up") later when chests are implemented.
# Deprecated auto-toggle behaviour removed: callers must explicitly request "chest" or "level_up"
## (keep backward-compatible functions below)


func healthUp():
	GameData.player_stats["health"] += 20

func reloadUp():
	GameData.player_stats["reload_speed"] *= 1.1  # 10% faster

func meleeUp():
	GameData.player_stats["melee_damage"] += 5

func meleeSpeedUp():
	GameData.player_stats["melee_speed"] *= 1.1  # 10% faster

func meleeKnockbackUp():
	GameData.player_stats["melee_knockback"] += 50

func rangedDamageUp():
	GameData.player_stats["ranged_damage"] += 10

func rangedKnockbackUp():
	GameData.player_stats["ranged_knockback"] += 200

func bulletSpeedUp():
	GameData.player_stats["bullet_speed"] *= 1.1 # 10% faster


func stariNoz():
	GameData.player_stats["melee_damage"] += 10
	GameData.player_stats["melee_speed"] *= 0.95

#func kafaSNogu():
	#if "move_speed" in GameData.player_stats:
		#GameData.player_stats["move_speed"] *= 1.15

func penzionerskiRefleksi():
	GameData.player_stats["reload_speed"] *= 0.9
	GameData.player_stats["health"] += 30

func turskiMetak():
	GameData.player_stats["bullet_speed"] *= 1.2
	GameData.player_stats["ranged_knockback"] -= 100

func letvaPionirska():
	GameData.player_stats["melee_knockback"] += 500

func slobodaNarodu():
	GameData.player_stats["health"] += 50

func sejtanovaMunicija():
	GameData.player_stats["ranged_damage"] *= 1.15
	GameData.player_stats["reload_speed"] *= 0.85

# Tarik upgrade functions
func tarikSpeedUp():
	# Add Tarik speed upgrade logic here
	# This would modify Tarik's movement speed stats
	# Prefer to use GameData API if present
	if GameData.has_method("increment_card_level"):
		GameData.increment_card_level("tarik_upgrades", "tarik_speed")
	else:
		pass

func tarikDamageUp():
	# Add Tarik damage upgrade logic here  
	if GameData.has_method("increment_card_level"):
		GameData.increment_card_level("tarik_upgrades", "tarik_damage")
	else:
		pass

func tarikEquipGranade():
	# Enable or level up Tarik's granade ability using existing card_levels system
	# The card level tracks how many times this ability has been picked/upgraded
	var current_level = GameData.get_card_level("tarik_upgrades", "tarik_granade")
	
	# Increment the card level (this is what tracks the ability power)
	if GameData.has_method("increment_card_level"):
		var new_level = GameData.increment_card_level("tarik_upgrades", "tarik_granade")
		print("[CardPool] Tarik granade ability at level: ", new_level)
	else:
		print("[CardPool] Tarik granade ability unlocked/upgraded!")

func swapMeleeToLetva():
	GameData.player.weapon_change("letva", false)

func swapMeleeToNoz():
	GameData.player.weapon_change("noz", false)

func swapRangedToPixelPistol():
	GameData.player.weapon_change("pixel_pistol", true)

func swapRangedToPixelShotgun():
	GameData.player.weapon_change("pixel_shotgun", true)

func swapRangedToPixelAK():
	GameData.player.weapon_change("pixel_ak", true)

func swapRangedToPixelM16():
	GameData.player.weapon_change("pixel_m16", true)

func swapRangedToPixelThompson():
	GameData.player.weapon_change("pixel_thompson", true)

func swapRangedToPracka():
	GameData.player.weapon_change("pracka", true)

func swapRangedToPistolj():
	GameData.player.weapon_change("pistolj", true)

func swapRangedToPumparica():
	GameData.player.weapon_change("pumparica", true)

func swapRangedToUzi():
	GameData.player.weapon_change("uzi", true)

# Generic weapon swap function for easier extension
func swap_to_weapon(weapon_name: String):
	var is_ranged = WeaponRegistry.is_ranged_weapon(weapon_name)
	GameData.player.weapon_change(weapon_name, is_ranged)

# Utility: get card list by category (unchanged semantics)
func get_cards_by_category(category: String) -> Array:
	match category:
		"player_upgrades":
			return player_upgrade_cards
		"tarik_upgrades": 
			return tarik_upgrade_cards
		"new_weapons":
			return weapon_cards
		_:
			return []

# Safe getter for a card object by id across categories
func get_card_by_id(card_id: String) -> Dictionary:
	# Search all categories for the card
	for card in player_upgrade_cards:
		if card.id == card_id:
			return card
	for card in tarik_upgrade_cards:
		if card.id == card_id:
			return card
	for card in weapon_cards:
		if card.id == card_id:
			return card
	return {}

# Helper: pick a random entry from a pool avoiding used ids.
# Moved to top-level so it can be called like a normal function from multiple places.
func _pick_from_pool(pool: Array, used_ids: Dictionary) -> Dictionary:
	var available = []
	for p in pool:
		if not used_ids.has(p.id):
			available.append(p)
	if available.size() == 0:
		return {}
	available.shuffle()
	var sel = available[0]
	used_ids[sel.id] = true
	return sel

# === Dynamic weapon upgrade cards (level_up) ===
func create_weapon_upgrade_card() -> Dictionary:
	print("[CardPool:create_weapon_upgrade_card] Called")
	if not GameData.player:
		print("[CardPool:create_weapon_upgrade_card] No player found, returning empty")
		return {}
	
	var weapon_info = GameData.player.get_current_weapon_info()
	var current_weapon = GameData.player.get_current_weapon()
	
	if not current_weapon or not current_weapon.has_method("levelUp"):
		print("[CardPool:create_weapon_upgrade_card] No weapon or weapon doesn't support levelUp, returning empty")
		return {}  # Current weapon doesn't support upgrading
	
	var current_level = current_weapon.get_weapon_level()
	print("[CardPool:create_weapon_upgrade_card] Current weapon: ", current_weapon.weapon_name, " at level ", current_level)
	
	# Maximum level is 10
	if current_level >= 10:
		print("[CardPool:create_weapon_upgrade_card] Weapon at max level, returning empty")
		return {}  # Weapon is already at max level
	
	var next_level = current_level + 1
	var next_damage = current_weapon.get_next_level_damage()
	
	var cost = 60 + (current_level * 25)  # Better cost scaling for 10 levels
	
	var card = {
		"id": "upgrade_current_weapon",
		"name": "Nadogradi " + weapon_info.display_name,
		"description": "Nadogradi " + weapon_info.display_name + " na nivo " + str(next_level) + "/10 (šteta: " + str(int(next_damage)) + ")",
		"apply": upgrade_current_weapon,
		"cost": cost,
		"acquisition": "level_up",
		"levelable": true,
		"max_level": 10
	}
	print("[CardPool:create_weapon_upgrade_card] Created card: ", card["name"])
	print("[CardPool:create_weapon_upgrade_card] Description: ", card["description"])
	return card

# Function to upgrade the current weapon
func upgrade_current_weapon():
	print("[CardPool:upgrade_current_weapon] Called")
	if not GameData.player:
		print("[CardPool:upgrade_current_weapon] ERROR: No player found in GameData!")
		return
	
	var current_weapon = GameData.player.get_current_weapon()
	print("[CardPool:upgrade_current_weapon] Current weapon: ", current_weapon.weapon_name if current_weapon else "NULL")
	
	if current_weapon and current_weapon.has_method("levelUp"):
		print("[CardPool:upgrade_current_weapon] Calling levelUp() on ", current_weapon.weapon_name)
		current_weapon.levelUp()
		print("[CardPool:upgrade_current_weapon] Successfully upgraded weapon")
	else:
		print("[CardPool:upgrade_current_weapon] ERROR: Current weapon cannot be upgraded!")
		if current_weapon:
			print("[CardPool:upgrade_current_weapon] Weapon exists but doesn't have levelUp method")
		else:
			print("[CardPool:upgrade_current_weapon] No current weapon found")

# Create dynamic Tarik weapon upgrade card based on his current weapon
func create_tarik_weapon_upgrade_card() -> Dictionary:
	var tarik = get_tarik_reference()
	if not tarik or not tarik.current_weapon:
		return {}
	
	var current_weapon = tarik.current_weapon
	if not current_weapon.has_method("levelUp"):
		return {}  # Tarik's current weapon doesn't support upgrading
	
	var current_level = current_weapon.get_weapon_level()
	
	# Maximum level is 10
	if current_level >= 10:
		return {}  # Tarik's weapon is already at max level
	
	var next_level = current_level + 1
	var next_damage = current_weapon.get_next_level_damage()
	var weapon_display_name = WeaponRegistry.get_weapon_display_name(current_weapon.weapon_name)
	
	var cost = 50 + (current_level * 20)  # Slightly cheaper than player upgrades
	
	return {
		"id": "upgrade_tarik_weapon",
		"name": "Nadogradi Tarikovo Oružje",
		"description": "Nadogradi Tarikov " + weapon_display_name + " na nivo " + str(next_level) + "/10 (šteta: " + str(int(next_damage)) + ")",
		"apply": upgrade_tarik_weapon,
		"cost": cost,
		"acquisition": "level_up",
		"levelable": true,
		"max_level": 10
	}

# Function to upgrade Tarik's current weapon
func upgrade_tarik_weapon():
	print("[CardPool:upgrade_tarik_weapon] Called")
	var tarik = get_tarik_reference()
	if not tarik or not tarik.current_weapon:
		print("[CardPool:upgrade_tarik_weapon] ERROR: Could not find Tarik or his weapon!")
		if not tarik:
			print("[CardPool:upgrade_tarik_weapon] Tarik reference is NULL")
		else:
			print("[CardPool:upgrade_tarik_weapon] Tarik exists but has no current_weapon")
		return
	
	var current_weapon = tarik.current_weapon
	print("[CardPool:upgrade_tarik_weapon] Tarik's weapon: ", current_weapon.weapon_name)
	
	if current_weapon and current_weapon.has_method("levelUp"):
		print("[CardPool:upgrade_tarik_weapon] Calling levelUp() on Tarik's ", current_weapon.weapon_name)
		current_weapon.levelUp()
		print("[CardPool:upgrade_tarik_weapon] Tarik's weapon upgraded successfully!")
	else:
		print("[CardPool:upgrade_tarik_weapon] ERROR: Tarik's current weapon cannot be upgraded!")
		if current_weapon:
			print("[CardPool:upgrade_tarik_weapon] Weapon exists but doesn't have levelUp method")

# === TARIK WEAPON FUNCTIONS ===
func tarikEquipPixelPistol():
	var tarik = get_tarik_reference()
	if tarik:
		tarik.equip_weapon("pixel_pistol")

func tarikEquipPixelShotgun():
	var tarik = get_tarik_reference()
	if tarik:
		tarik.equip_weapon("pixel_shotgun")

func tarikEquipPixelAK():
	var tarik = get_tarik_reference()
	if tarik:
		tarik.equip_weapon("pixel_ak")

func tarikEquipM16():
	var tarik = get_tarik_reference()
	if tarik:
		tarik.equip_weapon("pixel_m16")

func tarikEquipThompson():
	var tarik = get_tarik_reference()
	if tarik:
		tarik.equip_weapon("pixel_thompson")

# Helper function to find Tarik in the scene
func get_tarik_reference():
	# Use GameData reference (similar to how player reference works)
	var tarik = GameData.tarik
	
	if not tarik:
		print("ERROR: Could not find Tarik to equip weapon! Make sure Tarik is initialized.")
	
	return tarik

# === New event helpers ===
# Safe accessor for a card's current level (relies on GameData if possible)
func _get_card_level(category: String, card_id: String) -> int:
	# Prefer GameData API if present
	if GameData.has_method("get_card_level"):
		return GameData.get_card_level(category, card_id)
	# Common GameData storage fallbacks
	if "card_levels" in GameData:
		var key = category + ":" + card_id
		if GameData.card_levels.has(key):
			return int(GameData.card_levels[key])
	return 0

# Check whether a card is unlocked in the upgrades menu (persistent purchase)
func _is_card_unlocked_persistent(category: String, card_id: String) -> bool:
	if GameData.has_method("is_card_unlocked"):
		return GameData.is_card_unlocked(category, card_id)
	# Fallback structure
	if "unlocked_cards" in GameData:
		if GameData.unlocked_cards.has(category):
			return card_id in GameData.unlocked_cards[category]
	return false

# Check whether the player currently has the card in this run
func _is_card_in_run(category: String, card_id: String) -> bool:
	# Prefer GameData API if present
	if GameData.has_method("has_run_card"):
		return GameData.has_run_card(category, card_id)
	# Fallback: check run_data table for owned cards (common pattern)
	if "run_data" in GameData and "owned_cards" in GameData.run_data:
		var key = category + ":" + card_id
		return GameData.run_data.owned_cards.has(key) and GameData.run_data.owned_cards[key]
	return false

# Grant a card to the current run (called when picking a chest card)
func _grant_card_to_run(category: String, card_dict: Dictionary) -> void:
	var card_id = card_dict.id
	# Prefer GameData API
	if GameData.has_method("grant_run_card"):
		GameData.grant_run_card(category, card_id)
		# After recording ownership, apply immediate effect for chest-type cards (weapon equips, swaps)
		if card_dict.has("apply"):
			var ap = card_dict["apply"]
			if ap is Callable:
				ap.call()
		return
	if GameData.has_method("add_run_card"):
		GameData.add_run_card(category, card_id)
		if card_dict.has("apply"):
			var ap2 = card_dict["apply"]
			if ap2 is Callable:
				ap2.call()
		return
	# Last-resort: mark in run_data structure if available
	if "run_data" in GameData:
		if not ("owned_cards" in GameData.run_data):
			GameData.run_data.owned_cards = {}
		GameData.run_data.owned_cards[category + ":" + card_id] = true
		if card_dict.has("apply"):
			var ap3 = card_dict["apply"]
			if ap3 is Callable:
				ap3.call()

# Level up a card (called when choosing a level-up card)
func _level_up_card(category: String, card_dict: Dictionary) -> void:
	var card_id = card_dict.id
	print("[CardPool:_level_up_card] Leveling up card: ", card_id, " in category: ", category)
	
	# Check if this is a weapon upgrade card
	if card_id == "upgrade_current_weapon" or card_id == "upgrade_tarik_weapon":
		print("[CardPool:_level_up_card] This is a weapon upgrade card, calling apply function directly")
		# For weapon upgrades, call the apply function directly
		if card_dict.has("apply") and card_dict["apply"] is Callable:
			card_dict["apply"].call()
			print("[CardPool:_level_up_card] Apply function called for weapon upgrade")
		else:
			print("[CardPool:_level_up_card] ERROR: No apply function found for weapon upgrade!")
		return
	
	# For other cards, use GameData API to increment level
	# Prefer GameData API
	if GameData.has_method("increment_card_level"):
		print("[CardPool:_level_up_card] Incrementing card level via GameData.increment_card_level")
		GameData.increment_card_level(category, card_id)
		print("[CardPool:_level_up_card] Card level incremented")
		
		# After incrementing level, also apply the effect
		if card_dict.has("apply") and card_dict["apply"] is Callable:
			print("[CardPool:_level_up_card] Applying card effect for ", card_id)
			card_dict["apply"].call()
		return
	# If GameData doesn't provide increment_card_level we store the level locally
	# Fallback: store level in GameData.card_levels
	print("[CardPool:_level_up_card] Using fallback level storage")
	if not ("card_levels" in GameData):
		GameData.card_levels = {}
	var key = category + ":" + card_id
	var current = 0
	if GameData.card_levels.has(key):
		current = int(GameData.card_levels[key])
	GameData.card_levels[key] = current + 1
	print("[CardPool:_level_up_card] Card ", key, " level set to ", current + 1, " (fallback)")
	
	# Apply the effect after incrementing
	if card_dict.has("apply") and card_dict["apply"] is Callable:
		print("[CardPool:_level_up_card] Applying card effect (fallback path)")
		card_dict["apply"].call()

# Get chest choices: unlocked in upgrades menu but not yet granted this run,
# and allowed to be given by chest (acquisition == "chest" or "both").
func get_chest_choices(amount: int) -> Array:
	print("=== GET_CHEST_CHOICES called, amount: ", amount, " ===")
	# Build category-specific pools (do not slice yet)
	var player_pool = []
	var tarik_pool = []
	var weapon_pool = []
	# player upgrades
	for card in player_upgrade_cards:
		var acquisition = card.get("acquisition","chest")
		if acquisition == "chest" or acquisition == "both":
			if _is_card_unlocked_persistent("player_upgrades", card.id) and not _is_card_in_run("player_upgrades", card.id):
				var c = card.duplicate()
				c["category"] = "player_upgrades"
				player_pool.append(c)
	# tarik upgrades
	for card in tarik_upgrade_cards:
		var acquisition = card.get("acquisition","chest")
		if acquisition == "chest" or acquisition == "both":
			# Tarik weapon equips (chest, non-levelable) should be repeatable so the player can swap Tarik multiple times.
			var should_include_tarik = false
			if _is_card_unlocked_persistent("tarik_upgrades", card.id):
				# If this is a chest-only, non-levelable equip (weapon), allow even if already in run
				if acquisition == "chest" and not card.get("levelable", false):
					should_include_tarik = true
				else:
					# Otherwise only include if not already in run
					if not _is_card_in_run("tarik_upgrades", card.id):
						should_include_tarik = true
			if should_include_tarik:
				var c2 = card.duplicate()
				c2["category"] = "tarik_upgrades"
				tarik_pool.append(c2)
	# weapons
	for card in weapon_cards:
		var acquisition = card.get("acquisition","chest")
		if acquisition == "chest" or acquisition == "both":
			# Weapon swap cards should remain available even after being chosen once so the player can swap multiple times.
			if _is_card_unlocked_persistent("new_weapons", card.id):
				var c3 = card.duplicate()
				c3["category"] = "new_weapons"
				weapon_pool.append(c3)

	print("Pool sizes - weapons: ", weapon_pool.size(), ", tarik: ", tarik_pool.size(), ", player: ", player_pool.size())
	
	# Also include any dynamic equips that might be available (for chest these are in tarik/player lists)
	# Now pick in order: weapon -> tarik -> player, filling remaining slots from any pool if needed
	var chosen = []
	var used_ids = {}

	# helper to pick random from a pool, avoiding used ids
	# uses top-level _pick_from_pool

	# weapon slot (prefer new_weapons)
	var w = _pick_from_pool(weapon_pool, used_ids)
	print("Picked weapon card: ", w.get("name", "NONE"))
	if not w.is_empty():
		chosen.append(w)

	# tarik slot
	var t = _pick_from_pool(tarik_pool, used_ids)
	print("Picked tarik card: ", t.get("name", "NONE"))
	if not t.is_empty():
		chosen.append(t)

	# player slot
	var p = _pick_from_pool(player_pool, used_ids)
	print("Picked player card: ", p.get("name", "NONE"))
	if not p.is_empty():
		chosen.append(p)
	
	print("Chosen after category picks: ", chosen.size(), " cards")

	# If we still need more cards, create a combined pool and fill
	if chosen.size() < amount:
		var combined = []
		combined += weapon_pool
		combined += tarik_pool
		combined += player_pool
		# remove duplicates and already used
		var remaining = []
		for c in combined:
			if not used_ids.has(c.id):
				remaining.append(c)
		if remaining.size() > 0:
			remaining.shuffle()
			var need = amount - chosen.size()
			for i in range(min(need, remaining.size())):
				used_ids[remaining[i].id] = true
				chosen.append(remaining[i])
	
	print("Final chosen cards: ", chosen.size())
	for card in chosen:
		print("  - ", card.get("name", "Unknown"), " (", card.get("category", "?"), ")")
	print("=== END GET_CHEST_CHOICES ===")
	
	return chosen

# Get level-up choices: cards that are present in the run and are levelable and not at max level
func get_level_up_choices(amount: int) -> Array:
	print("=== GET_LEVEL_UP_CHOICES called, amount: ", amount, " ===")
	# Build pools for level-upable cards
	var player_pool = []
	var tarik_pool = []
	var weapon_pool = []

	for card in player_upgrade_cards:
		if card.get("levelable", false):
			var lvl = _get_card_level("player_upgrades", card.id)
			if _is_card_in_run("player_upgrades", card.id) and lvl < card.get("max_level", 1):
				var cp = card.duplicate()
				cp["category"] = "player_upgrades"
				cp["level"] = lvl
				player_pool.append(cp)
	for card in tarik_upgrade_cards:
		if card.get("levelable", false):
			var lvl2 = _get_card_level("tarik_upgrades", card.id)
			if _is_card_in_run("tarik_upgrades", card.id) and lvl2 < card.get("max_level", 1):
				var ct = card.duplicate()
				ct["category"] = "tarik_upgrades"
				ct["level"] = lvl2
				tarik_pool.append(ct)
	# dynamic weapon upgrade cards for player/tarik
	var player_weapon_card = create_weapon_upgrade_card()
	if player_weapon_card.size() > 0:
		var pw = player_weapon_card.duplicate()
		pw["category"] = "player_weapon"
		pw["level"] = _get_card_level("player_weapon", "upgrade_current_weapon")
		weapon_pool.append(pw)
	var tarik_weapon_card = create_tarik_weapon_upgrade_card()
	if tarik_weapon_card.size() > 0:
		var tw = tarik_weapon_card.duplicate()
		tw["category"] = "tarik_weapon"
		tw["level"] = _get_card_level("tarik_weapon", "upgrade_tarik_weapon")
		weapon_pool.append(tw)

	print("Pool sizes - weapons: ", weapon_pool.size(), ", tarik: ", tarik_pool.size(), ", player: ", player_pool.size())

	# Now pick in order: weapon -> tarik -> player
	var chosen = []
	var used_ids = {}

	# Now pick in order: weapon -> tarik -> player
	var w = _pick_from_pool(weapon_pool, used_ids)
	print("Picked weapon card: ", w.get("name", "NONE"))
	if not w.is_empty():
		chosen.append(w)
	var t = _pick_from_pool(tarik_pool, used_ids)
	print("Picked tarik card: ", t.get("name", "NONE"))
	if not t.is_empty():
		chosen.append(t)
	var p = _pick_from_pool(player_pool, used_ids)
	print("Picked player card: ", p.get("name", "NONE"))
	if not p.is_empty():
		chosen.append(p)
	
	print("Chosen after category picks: ", chosen.size(), " cards")

	# Fill remaining from combined pool
	if chosen.size() < amount:
		var combined = []
		combined += weapon_pool
		combined += tarik_pool
		combined += player_pool
		var remaining = []
		for c in combined:
			if not used_ids.has(c.id):
				remaining.append(c)
		if remaining.size() > 0:
			remaining.shuffle()
			var need = amount - chosen.size()
			for i in range(min(need, remaining.size())):
				used_ids[remaining[i].id] = true
				chosen.append(remaining[i])
	
	print("Final chosen cards: ", chosen.size())
	for card in chosen:
		print("  - ", card.get("name", "Unknown"), " (", card.get("category", "?"), ")")
	print("=== END GET_LEVEL_UP_CHOICES ===")

	return chosen

# Generic event card getter:
# mode = "auto" (default) toggles chest/level_up each call (temporary behaviour)
# mode = "chest" forces chest choices
# mode = "level_up" forces level-up choices
func get_event_cards(amount: int, mode: String = "level_up") -> Array:
	# mode must be exactly "chest" or "level_up"; default to "level_up" for clarity
	if mode == "chest":
		return get_chest_choices(amount)
	return get_level_up_choices(amount)

# Apply selection from a chest (grant new ability / swap weapon)
# selection is the dictionary returned by get_chest_choices entries: {"card": card, "category": cat}
func apply_chest_selection(selection: Dictionary) -> void:
	if not selection:
		return
	# selection is now a flat card dict with a "category" field
	var card = selection
	var category = selection.get("category", "")
	# grant persistent-run ability or call apply
	_grant_card_to_run(category, card)

# Apply selection from a level-up (improve an existing ability)
# selection is the dictionary returned by get_level_up_choices entries: {"card": card, "category": cat}
func apply_levelup_selection(selection: Dictionary) -> void:
	print("[CardPool:apply_levelup_selection] Called with selection")
	if not selection:
		print("[CardPool:apply_levelup_selection] ERROR: Empty selection!")
		return
	# selection is now a flat card dict with a "category" field
	var card = selection
	var category = selection.get("category", "")
	var card_id = selection.get("id", "")
	var card_name = selection.get("name", "")
	print("[CardPool:apply_levelup_selection] Card: ", card_name, " (", card_id, ") in category: ", category)
	# increment level (use GameData API if exists) or call apply directly
	_level_up_card(category, card)

# Existing helper: get random cards (kept for backward compatibility)
# Now delegates to event system with auto toggling behaviour
func get_random_cards(amount: int) -> Array:
	# kept for compatibility: return level-up choices by default
	return get_event_cards(amount, "level_up")
