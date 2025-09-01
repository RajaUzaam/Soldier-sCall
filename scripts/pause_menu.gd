extends Control

@onready var pause_menu: Panel = $PauseMenu
@onready var settings: Control = $settings


func _on_resume_pressed() -> void:
	get_tree().paused = false
	hide()


func _on_settings_pressed() -> void:
	pause_menu.hide()
	settings.show()


func _on_leave_pressed() -> void:
	get_tree().paused = false
	Network.leave_game()
