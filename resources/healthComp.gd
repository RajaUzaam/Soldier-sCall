extends Node
class_name HealthComponent

signal died(attacker_id: int)
signal health_changed(current_health: float)
signal sheild_changed(current_sheild: float)
@export var health: float
@export var sheild: float
@export var max_health: float

func _ready():
	Globals.health_comp = self

func take_damage(attacker_id: int, amount: float):
	if sheild > 0:
		sheild = max(sheild-amount, 0)
		sheild_changed.emit(sheild)
	else:
		health = max(health-amount, 0)
		health_changed.emit(health)

	if health == 0:
		died.emit(attacker_id)

func heal(amount: float):
	health = min(health+amount, max_health)
	health_changed.emit(health)

func reset_health():
	health = max_health
	health_changed.emit(health)
