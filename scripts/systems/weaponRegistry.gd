# WeaponRegistry - Manages weapon types and handles weapon instantiation
extends Node

# Dictionary mapping weapon names to their scene paths and properties
var weapon_data = {
	# Melee weapons
	"noz": {
		"scene_path": "res://assets/textures/characters/player/noz.tscn",
		"type": "melee",
		"display_name": "Nož"
	},
	"letva": {
		"scene_path": "res://scenes/weapons/letva.tscn", 
		"type": "melee",
		"display_name": "Letva"
	},
	
	# Ranged weapons
	"pixel_pistol": {
		"scene_path": "res://scenes/weapons/pixel_pistol.tscn",
		"type": "ranged",
		"display_name": "Pixel Pistolj"
	},
	"pixel_shotgun": {
		"scene_path": "res://scenes/weapons/pixel_shotgun.tscn",
		"type": "ranged",
		"display_name": "Pixel Pumparica"
	},
	"pixel_ak": {
		"scene_path": "res://scenes/weapons/pixel_ak.tscn",
		"type": "ranged",
		"display_name": "Pixel AK-47"
	},
	"pixel_m16": {
		"scene_path": "res://scenes/weapons/pixel_m16.tscn",
		"type": "ranged",
		"display_name": "Pixel M16"
	},
	"pixel_thompson": {
		"scene_path": "res://scenes/weapons/pixel_thompson.tscn",
		"type": "ranged",
		"display_name": "Pixel Thompson"
	},
	"pistolj": {
		"scene_path": "res://scenes/weapons/pistolj.tscn",
		"type": "ranged", 
		"display_name": "Pistolj"
	},
	"uzi": {
		"scene_path": "res://scenes/weapons/uzi.tscn",
		"type": "ranged",
		"display_name": "Uzi"
	},
	"pumparica": {
		"scene_path": "res://scenes/weapons/pumparica.tscn",
		"type": "ranged",
		"display_name": "Pumparica"
	},
	"pracka": {
		"scene_path": "res://scenes/weapons/pracka.tscn", 
		"type": "ranged",
		"display_name": "Prača"
	}
}

# Get weapon scene by name
func get_weapon_scene(weapon_name: String) -> PackedScene:
	if weapon_name in weapon_data:
		return load(weapon_data[weapon_name].scene_path)
	
	push_error("Weapon not found: " + weapon_name)
	return null

# Check if weapon is ranged
func is_ranged_weapon(weapon_name: String) -> bool:
	if weapon_name in weapon_data:
		return weapon_data[weapon_name].type == "ranged"
	return false

# Get display name
func get_weapon_display_name(weapon_name: String) -> String:
	if weapon_name in weapon_data:
		return weapon_data[weapon_name].display_name
	return weapon_name

# Get all weapons of a specific type
func get_weapons_by_type(type: String) -> Array:
	var weapons = []
	for weapon_name in weapon_data.keys():
		if weapon_data[weapon_name].type == type:
			weapons.append(weapon_name)
	return weapons

# Add new weapon to registry (for easy extension)
func register_weapon(weapon_name: String, scene_path: String, type: String, display_name: String = ""):
	weapon_data[weapon_name] = {
		"scene_path": scene_path,
		"type": type,
		"display_name": display_name if display_name != "" else weapon_name
	}