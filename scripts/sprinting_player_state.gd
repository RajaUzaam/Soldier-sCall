class_name SprintingPlayerState

extends State

@onready var walking: AudioStreamPlayer3D = $"../../walking"
@onready var sprinting: AudioStreamPlayer3D = $"../../sprinting"
@onready var player: CharacterBody3D = $"../.."

func update(_delta) -> void:
	walking.stop()
	if !sprinting.playing:
		sprinting.play()
	if player.velocity.length() == 0:
		transition.emit("IdlePlayerState")
	elif !player.is_on_floor():
		transition.emit("JumpingPlayerState")

func _input(event) -> void:
	if event.is_action_released("sprint"):
		transition.emit("WalkingPlayerState")
