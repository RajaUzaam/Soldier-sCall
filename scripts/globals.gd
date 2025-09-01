extends Node

var player: CharacterBody3D
var health_comp: HealthComponent
var player_info: Dictionary = {
	"health": 100,
	"sheild": 100,
	"kills": 0,
	"deaths": 0,
	"ammo": {
		"heavy": 80,
		"light": 100,
		"sniper": 20,
		"shells": 30
	},
	"explosives": {
		"frag_grenades": 3,
		"smoke": 2
	},
	"weapons": {
		"W1": {},
		"W2": {},
		"W3": {},
		"W4": {}
	}
}

var weapons: Dictionary = {
	"pistolM": "res://weapons/weapon_resources/pistolM.tscn",
	"smgL": "res://weapons/weapon_resources/smgL.tscn"
}

func reset() -> void:
	var kills: int = player_info["kills"]
	var deaths: int = player_info["deaths"]
	health_comp.health = 100
	health_comp.sheild = 100
	player.position = Vector3(0, 0, 0)
	player_info = {
		"health": 100,
		"sheild": 100,
		"kills": kills,
		"deaths": deaths,
		"ammo": {
			"heavy": 80,
			"light": 100,
			"sniper": 20,
			"shells": 30
		},
		"explosives": {
			"frag_grenades": 3,
			"smoke": 2
		},
		"weapons": {
			"W1": {},
			"W2": {},
			"W3": {},
			"W4": {}
		}
	}
