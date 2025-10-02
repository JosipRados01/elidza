extends Node

# Cards organized by categories
var player_upgrade_cards = [
	{
		"id": "max_hp",
		"name": "Ćevap S Vezom",
		"description": "Increase max HP by 20.",
		"apply": healthUp,
		"cost": 50
	},
	{
		"id": "reload_speed",
		"name": "Municija Iz Šverca",
		"description": "Reload 10% faster.",
		"apply": reloadUp,
		"cost": 75
	},
	{
		"id": "melee_boost",
		"name": "Baščaršijska Oštrica",
		"description": "Melee damage +5.",
		"apply": meleeUp,
		"cost": 80
	},
	{
		"id": "melee_speed",
		"name": "Mlati K'o Komšija",
		"description": "Melee attack speed +10%.",
		"apply": meleeSpeedUp,
		"cost": 90
	},
	{
		"id": "melee_knockback",
		"name": "Šaka K'o Cigla",
		"description": "Melee knockback +50.",
		"apply": meleeKnockbackUp,
		"cost": 60
	},
	{
		"id": "ranged_damage",
		"name": "Metak Iz Tuzle",
		"description": "Ranged damage +10.",
		"apply": rangedDamageUp,
		"cost": 85
	},
	{
		"id": "ranged_knockback",
		"name": "Pucaj petarde",
		"description": "Ranged knockback +200.",
		"apply": rangedKnockbackUp,
		"cost": 70
	},
	{
		"id": "bullet_speed",
		"name": "Brzi Ko Prijava na Birou",
		"description": "Bullet speed +10%.",
		"apply": bulletSpeedUp,
		"cost": 65
	},
	{
		"id": "stari_noz",
		"name": "Stari Nož",
		"description": "Melee damage +10, ali -5% speed.",
		"apply": stariNoz,
		"cost": 95
	},
	{
		"id": "penzionerski_refleksi",
		"name": "Penzionerski Refleksi",
		"description": "Reload speed -10%, health +30.",
		"apply": penzionerskiRefleksi,
		"cost": 110
	},
	{
		"id": "turski_metak",
		"name": "Turski Metak",
		"description": "Bullet speed +20%, knockback -100.",
		"apply": turskiMetak,
		"cost": 100
	},
	{
		"id": "letva_pionirska",
		"name": "Letva iz Pionirske",
		"description": "Melee knockback +500.",
		"apply": letvaPionirska,
		"cost": 120
	},
	{
		"id": "sloboda_narodu",
		"name": "Sloboda Narodu",
		"description": "Max HP +50.",
		"apply": slobodaNarodu,
		"cost": 130
	},
	{
		"id": "sejtanova_municija",
		"name": "Šejtanova Municija",
		"description": "Ranged damage +15%, reload 15% sporiji.",
		"apply": sejtanovaMunicija,
		"cost": 140
	},
	{
		"id": "jaranova_rakija",
		"name": "Jaranova Rakija",
		"description": "Heal 50 HP instantly, lose 10 later.",
		"apply": jaranovaRakija,
		"cost": 80
	}
]

var tarik_upgrade_cards = [
	# Add Tarik-specific upgrade cards here
	{
		"id": "tarik_speed",
		"name": "Brži Tarik",
		"description": "Tarik se kreće 20% brže.",
		"apply": tarikSpeedUp,
		"cost": 90
	},
	{
		"id": "tarik_damage",
		"name": "Jači Tarik", 
		"description": "Tarik čini 15% više štete.",
		"apply": tarikDamageUp,
		"cost": 110
	},
	# Tarik weapon upgrades
	{
		"id": "tarik_pixel_pistol",
		"name": "Tarik Pixel Pištolj",
		"description": "Tarik nosi pixel pištolj - brže pucanje od osnovnog oružja.",
		"apply": tarikEquipPixelPistol,
		"cost": 110
	},
	{
		"id": "tarik_pixel_shotgun",
		"name": "Tarik Pixel Pumparica",
		"description": "Tarik nosi pixel pumparicu - rastura neprijatelje iz blizine.",
		"apply": tarikEquipPixelShotgun,
		"cost": 140
	},
	{
		"id": "tarik_pixel_ak",
		"name": "Tarik Pixel Kalašnikov",
		"description": "Tarik nosi pixel AK-47 - stabilno automatsko oružje.",
		"apply": tarikEquipPixelAK,
		"cost": 130
	},
	{
		"id": "tarik_m16",
		"name": "Tarik NATO Standard",
		"description": "Tarik nosi M16 - precizno pucanje na daljinu.",
		"apply": tarikEquipM16,
		"cost": 160
	},
	{
		"id": "tarik_thompson",
		"name": "Tarik Chicago Style",
		"description": "Tarik nosi Thompson - klasična automatska puška.",
		"apply": tarikEquipThompson,
		"cost": 150
	}
]

var weapon_cards = [
	{
		"id": "letva",
		"name": "Udri ga letvom",
		"description": "Promjeni blisko oruzje na letvu",
		"apply": swapMeleeToLetva,
		"cost": 100
	},
	{
		"id": "noz",
		"name": "Ne raspravljaj se s njim izbodi ga",
		"description": "Promjeni blisko oruzje na noz",
		"apply": swapMeleeToNoz,
		"cost": 80
	},
	{
		"id": "pixel_shotgun",
		"name": "Pixel Pumparica",
		"description": "Digitalna pumparica s rasponom",
		"apply": swapRangedToPixelShotgun,
		"cost": 150
	},
	{
		"id": "pixel_ak",
		"name": "Pixel AK-47",
		"description": "Automatska puška s rafalom od 3 metka",
		"apply": swapRangedToPixelAK,
		"cost": 180
	},
	{
		"id": "pixel_m16",
		"name": "Pixel M16",
		"description": "Precizna puška s rafalom od 2 metka",
		"apply": swapRangedToPixelM16,
		"cost": 170
	},
	{
		"id": "pixel_thompson",
		"name": "Pixel Thompson",
		"description": "Automatski mitraljez za kontinuiranu paljbu",
		"apply": swapRangedToPixelThompson,
		"cost": 200
	},
	{
		"id": "pracka",
		"name": "E reko STAE",
		"description": "Promjeni dalekometno oruzje na pracku",
		"apply": swapRangedToPracka,
		"cost": 120
	},
	{
		"id": "pixel_pistol",
		"name": "Pixel Pištolj",
		"description": "Moderan digitalni pištolj",
		"apply": swapRangedToPixelPistol,
		"cost": 110
	},
	{
		"id": "pistolj",
		"name": "Piu Piu",
		"description": "Promjeni dalekometno oruzje na pistolj",
		"apply": swapRangedToPistolj,
		"cost": 90
	},
	{
		"id": "pumparica",
		"name": "Raspad sistema",
		"description": "Promjeni dalekometno oruzje na pumparicu",
		"apply": swapRangedToPumparica,
		"cost": 130
	},
	{
		"id": "uzi",
		"name": "Mali guzi vert",
		"description": "Promjeni dalekometno oruzje na uzi",
		"apply": swapRangedToUzi,
		"cost": 140
	}
]

# Combined cards for backward compatibility - only unlocked cards will be available
var cards = []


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

func jaranovaRakija():
	GameData.player_stats["health"] += 50
	# Za odgođeno oduzimanje 10 healtha — koristi Timer ako želiš vremensko kašnjenje:
	var timer = Timer.new()
	timer.wait_time = 5
	timer.one_shot = true
	timer.connect("timeout", Callable(self, "_on_rakija_timeout"))
	get_tree().root.add_child(timer) # error ovdje poziva .root na null
	timer.start()

func _on_rakija_timeout():
	GameData.player_stats["health"] -= 10

# Tarik upgrade functions
func tarikSpeedUp():
	# Add Tarik speed upgrade logic here
	# This would modify Tarik's movement speed stats
	pass

func tarikDamageUp():
	# Add Tarik damage upgrade logic here  
	# This would modify Tarik's damage stats
	pass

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

#func healBoostUp():
	#GameData.player_stats["ema_burger_heal"] += 10
#
#func spidDurationUp():
	#GameData.player_stats["amer_spid_duration"] += 3


func get_random_cards(amount: int) -> Array:
	# Get only unlocked cards
	var available_cards = []
	
	# Check each category for unlocked cards
	for card in player_upgrade_cards:
		if GameData.is_card_unlocked("player_upgrades", card.id):
			available_cards.append(card)
			
	for card in tarik_upgrade_cards:
		if GameData.is_card_unlocked("tarik_upgrades", card.id):
			available_cards.append(card)
			
	for card in weapon_cards:
		if GameData.is_card_unlocked("new_weapons", card.id):
			available_cards.append(card)
	
	# If no cards are unlocked, return empty array
	if available_cards.size() == 0:
		return []
	
	# Shuffle and return requested amount
	available_cards.shuffle()
	return available_cards.slice(0, min(amount, available_cards.size()))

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
