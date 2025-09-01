class_name JumpingPlayerState

extends State

@onready var walking: AudioStreamPlayer3D = $"../../walking"
@onready var sprinting: AudioStreamPlayer3D = $"../../sprinting"
@onready var player: CharacterBody3D = $"../.."

func update(_delta) -> void:
	walking.stop()
	sprinting.stop()
	if player.is_on_floor():
		transition.emit("IdlePlayerState")
