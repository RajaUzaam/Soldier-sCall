extends Control

@onready var game_panel: Panel = $Panel/VBoxContainer2/GAME_PANEL
@onready var audio_panel: Panel = $Panel/VBoxContainer2/AUDIO_PANEL
@export var goback_parent: Control
@onready var forwards: Button = $Panel/VBoxContainer2/GAME_PANEL/HBoxContainer3/VBoxContainer2/forward
@onready var backwards: Button = $Panel/VBoxContainer2/GAME_PANEL/HBoxContainer3/VBoxContainer2/backward
@onready var right: Button = $Panel/VBoxContainer2/GAME_PANEL/HBoxContainer3/VBoxContainer2/right
@onready var left: Button = $Panel/VBoxContainer2/GAME_PANEL/HBoxContainer3/VBoxContainer2/left
@onready var jump: Button = $Panel/VBoxContainer2/GAME_PANEL/HBoxContainer3/VBoxContainer2/jump
@onready var sprint: Button = $Panel/VBoxContainer2/GAME_PANEL/HBoxContainer3/VBoxContainer2/sprint
@onready var master_sound: HSlider = $Panel/VBoxContainer2/AUDIO_PANEL/HBoxContainer3/VBoxContainer2/masterSound

var selectedControl: Button

func _input(event) -> void:
	if selectedControl and event is InputEventKey:
		selectedControl.text = OS.get_keycode_string(event.keycode)
		InputMap.action_erase_events(selectedControl.name)
		var new_event: InputEventKey = InputEventKey.new()
		new_event.keycode = event.keycode
		InputMap.action_add_event(selectedControl.name, new_event)
		selectedControl = null

func _ready() -> void:
	forwards.pressed.connect(	func(): selectedControl = forwards; 	UiClicks.play())
	backwards.pressed.connect(	func(): selectedControl = backwards; 	UiClicks.play())
	right.pressed.connect(		func(): selectedControl = right; 		UiClicks.play())
	left.pressed.connect(		func(): selectedControl = left; 		UiClicks.play())
	jump.pressed.connect(		func(): selectedControl = jump;			UiClicks.play())
	sprint.pressed.connect(		func(): selectedControl = sprint; 		UiClicks.play())

func _on_game_pressed() -> void:
	game_panel.show()
	audio_panel.hide()


func _on_audio_pressed() -> void:
	game_panel.hide()
	audio_panel.show()


func _on_goback_pressed() -> void:
	hide()
	goback_parent.visible = true


func _on_master_sound_value_changed(value: float) -> void:
	var master_bus: int = AudioServer.get_bus_index("Master")
	var db: float = lerp(-60.0, 0.0, value / 100.0)
	AudioServer.set_bus_volume_db(master_bus, db)
