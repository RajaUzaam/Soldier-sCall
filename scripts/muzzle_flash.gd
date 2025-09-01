extends Node3D

@onready var omni_light: SpotLight3D = $OmniLight3D
@onready var particles: GPUParticles3D = $GPUParticles3D
@export var flash_time: float = 0.05

func _ready() -> void:
	omni_light.visible = false
	particles.one_shot = true

func muzzleFlash() -> void:
	omni_light.visible = true
	emitParticles()
	await get_tree().create_timer(flash_time).timeout
	omni_light.visible = false
	
func emitParticles() -> void:
	particles.emitting = true
