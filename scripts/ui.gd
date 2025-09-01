extends Control

@export var Weapon: Node3D
@onready var weapon_name: Label = $PlayerStats/MarginContainer/ordnance_info/WeaponName
@onready var current_ammo: Label = $PlayerStats/MarginContainer/ordnance_info/CurrentAmmo
@onready var health_bar: ProgressBar = $PlayerStats/MarginContainer/hpRecords/healthBar
@onready var debug_stats: Label = $PlayerStats/MarginContainer/HBoxContainer/DebugStats
@onready var pause_menu_btn: TextureButton = $OnscreenControls/MarginContainer/pause_menu
@onready var pause_menu: Control = $PauseMenu
@onready var sheild_bar: ProgressBar = $PlayerStats/MarginContainer/hpRecords/sheildBar
@onready var deaths: Label = $PlayerStats/MarginContainer/HBoxContainer/deaths
@onready var kills: Label = $PlayerStats/MarginContainer/HBoxContainer/kills


func _ready() -> void:
	pause_menu_btn.pressed.connect(open_pause_menu)

func _input(event) -> void:
	if event.is_action_pressed("debug"):
		debug_stats.visible = !debug_stats.visible
	if event.is_action_pressed("pause"):
		open_pause_menu()
		
func _process(_delta) -> void:
	debug_stats.text = "FPS: " + str(Engine.get_frames_per_second())
	weapon_name.text = Weapon.weapon.weapon_name
	current_ammo.text = str(Globals.player_info["ammo"][Weapon.weapon.weapon_type])
	health_bar.value = Globals.player_info["health"]
	sheild_bar.value = Globals.player_info["sheild"]
	deaths.text = str(Globals.player_info["deaths"])
	kills.text = str(Globals.player_info["kills"])

func open_pause_menu() -> void:
	pause_menu.show()
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	get_tree().paused = true
