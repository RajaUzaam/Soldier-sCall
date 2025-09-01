extends Control

@onready var mainlobby: VBoxContainer = $Mainlobby/Mainlobby
@onready var settings: Control = $Mainlobby/settings
@onready var _1v_1_btn: Button = $"Mainlobby/Mainlobby/VBoxContainer/1V1"
@onready var settings_btn: Button = $Mainlobby/Mainlobby/VBoxContainer/SETTINGS
@onready var quit: Button = $Mainlobby/Mainlobby/VBoxContainer/QUIT

func _ready() -> void:
	_1v_1_btn.pressed.connect(_on_v_1_pressed)
	settings_btn.pressed.connect(_on_settings_pressed)
	quit.pressed.connect(quit_btn_pressed)


func _on_v_1_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/MainMap.tscn")

func _on_settings_pressed() -> void:
	mainlobby.hide()
	settings.show()

func quit_btn_pressed() -> void:
	get_tree().quit()
