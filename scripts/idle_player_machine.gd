class_name IdlePlayerState

extends State
@onready var walking_sound: AudioStreamPlayer3D = $"../../walking"
@onready var player: CharacterBody3D = $"../.."

func update(_delta) -> void:
	walking_sound.stop()
	if player.velocity.length() > 0 and player.is_on_floor():
		transition.emit("WalkingPlayerState")
	elif player.is_on_floor():
		transition.emit("JumpingPlayerState")
