class_name WalkingPlayerState

extends State

@onready var walking_sound: AudioStreamPlayer3D = $"../../walking"
@onready var sprinting_sound: AudioStreamPlayer3D = $"../../sprinting"
@onready var player: CharacterBody3D = $"../.."

func update(_delta) -> void:
	sprinting_sound.stop()
	if !walking_sound.playing:
		walking_sound.play()
	if player.velocity.length() == 0 and player.is_on_floor():
		transition.emit("IdlePlayerState")
	elif !player.is_on_floor():
		transition.emit("JumpingPlayerState")

func _input(event) -> void:
	if event.is_action_pressed("sprint"):
		transition.emit("SprintingPlayerState")
