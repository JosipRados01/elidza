extends Node

# Each card is a dictionary with id, name, description, and effect function
var cards = [
	#{
		#"id": "max_hp",
		#"name": "Ćevap S Vezom",
		#"description": "Increase max HP by 20.",
		#"apply": healthUp
	#},
	#{
		#"id": "reload_speed",
		#"name": "Municija Iz Šverca",
		#"description": "Reload 10% faster.",
		#"apply": reloadUp
	#},
	#{
		#"id": "melee_boost",
		#"name": "Baščaršijska Oštrica",
		#"description": "Melee damage +5.",
		#"apply": meleeUp
	#},
	#{
		#"id": "melee_speed",
		#"name": "Mlati K'o Komšija",
		#"description": "Melee attack speed +10%.",
		#"apply": meleeSpeedUp
	#},
	#{
		#"id": "melee_knockback",
		#"name": "Šaka K'o Cigla",
		#"description": "Melee knockback +50.",
		#"apply": meleeKnockbackUp
	#},
	#{
		#"id": "ranged_damage",
		#"name": "Metak Iz Tuzle",
		#"description": "Ranged damage +10.",
		#"apply": rangedDamageUp
	#},
	#{
		#"id": "ranged_knockback",
		#"name": "Pucaj petarde",
		#"description": "Ranged knockback +200.",
		#"apply": rangedKnockbackUp
	#},
	#{
		#"id": "bullet_speed",
		#"name": "Brzi Ko Prijava na Birou",
		#"description": "Bullet speed +10%.",
		#"apply": bulletSpeedUp
	#},
	#{
		#"id": "stari_noz",
		#"name": "Stari Nož",
		#"description": "Melee damage +10, ali -5% speed.",
		#"apply": stariNoz
	#},
	##{
		##"id": "kafa_s_nogu",
		##"name": "Kafa s nogu",
		##"description": "Move speed +15%.",
		##"apply": kafaSNogu
	##},
	#{
		#"id": "penzionerski_refleksi",
		#"name": "Penzionerski Refleksi",
		#"description": "Reload speed -10%, health +30.",
		#"apply": penzionerskiRefleksi
	#},
	#{
		#"id": "turski_metak",
		#"name": "Turski Metak",
		#"description": "Bullet speed +20%, knockback -100.",
		#"apply": turskiMetak
	#},
	#{
		#"id": "letva_pionirska",
		#"name": "Letva iz Pionirske",
		#"description": "Melee knockback +500.",
		#"apply": letvaPionirska
	#},
	#{
		#"id": "sloboda_narodu",
		#"name": "Sloboda Narodu",
		#"description": "Max HP +50.",
		#"apply": slobodaNarodu
	#},
	#{
		#"id": "sejtanova_municija",
		#"name": "Šejtanova Municija",
		#"description": "Ranged damage +15%, reload 15% sporiji.",
		#"apply": sejtanovaMunicija
	#},
	#{
		#"id": "jaranova_rakija",
		#"name": "Jaranova Rakija",
		#"description": "Heal 50 HP instantly, lose 10 later.",
		#"apply": jaranovaRakija
	#},
	{
		"id": "letva",
		"name": "Udri ga letvom",
		"description": "Promjeni blisko oruzje na letvu",
		"apply": swapMeleeToLetva
	},
	{
		"id": "noz",
		"name": "Ne raspravljaj se s njim izbodi ga",
		"description": "Promjeni blisko oruzje na noz",
		"apply": swapMeleeToNoz
	},
	{
		"id": "pixel_shotgun",
		"name": "Pixel Pumparica",
		"description": "Digitalna pumparica s rasponom",
		"apply": swapRangedToPixelShotgun
	},
	{
		"id": "pixel_ak",
		"name": "Pixel AK-47",
		"description": "Automatska puška s rafalom od 3 metka",
		"apply": swapRangedToPixelAK
	},
	{
		"id": "pixel_m16",
		"name": "Pixel M16",
		"description": "Precizna puška s rafalom od 2 metka",
		"apply": swapRangedToPixelM16
	},
	{
		"id": "pixel_thompson",
		"name": "Pixel Thompson",
		"description": "Automatski mitraljez za kontinuiranu paljbu",
		"apply": swapRangedToPixelThompson
	},
	{
		"id": "pracka",
		"name": "E reko STAE",
		"description": "Promjeni dalekometno oruzje na pracku",
		"apply": swapRangedToPracka
	},
	{
		"id": "pixel_pistol",
		"name": "Pixel Pištolj",
		"description": "Moderan digitalni pištolj",
		"apply": swapRangedToPixelPistol
	},
	{
		"id": "pistolj",
		"name": "Piu Piu",
		"description": "Promjeni dalekometno oruzje na pistolj",
		"apply": swapRangedToPistolj
	},
	{
		"id": "pumparica",
		"name": "Raspad sistema",
		"description": "Promjeni dalekometno oruzje na pumparicu",
		"apply": swapRangedToPumparica
	},
	{
		"id": "uzi",
		"name": "Mali guzi vert",
		"description": "Promjeni dalekometno oruzje na uzi",
		"apply": swapRangedToUzi
	},
]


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
	var shuffled = cards.duplicate()
	shuffled.shuffle()
	return shuffled.slice(0, amount)
