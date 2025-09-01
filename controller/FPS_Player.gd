extends CharacterBody3D

@export_group("Speeds")
@export var look_speed : float = 0.002
@export var initial_speed: float = 1
@export var jump_velocity : float = 4.5
@export var sprint_speed : float = 10.0
@export var acceleration : float = 0.1
@export var deceleration : float = 0.25

@export_group("Input Actions")
@export var input_left : String = "ui_left"
@export var input_right : String = "ui_right"
@export var input_forward : String = "ui_up"
@export var input_back : String = "ui_down"
@export var input_jump : String = "ui_accept"
@export var input_sprint : String = "sprint"

var mouse_captured : bool = false
var look_rotation : Vector2
var move_speed : float = 0.0

## IMPORTANT REFERENCES
@onready var head: Node3D = $Head
@onready var collider: CollisionShape3D = $Collider

@onready var local_props: Node = $LocalProps
@onready var camera_3d: Camera3D = %Camera3D
@onready var username: Label3D = $Username
@onready var health_component: HealthComponent = $HealthComponent

signal game_started

func _enter_tree():
	set_multiplayer_authority(str(name).to_int())

func update_player() -> void:
	username.text = Network.player_infos[name.to_int()]["name"]
	game_started.emit()

func _ready() -> void:
	if multiplayer.get_unique_id() == str(name).to_int():
		Globals.player = self
	else:
		local_props.queue_free()
		camera_3d.queue_free()
	look_rotation.y = rotation.y
	look_rotation.x = head.rotation.x

func _unhandled_input(event: InputEvent) -> void:
	if not is_multiplayer_authority(): return
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		capture_mouse()
	if Input.is_key_pressed(KEY_ESCAPE):
		release_mouse()
	if mouse_captured and event is InputEventMouseMotion:
		rotate_look(event.relative)


func _input(event) -> void:
	if event.is_action_pressed(input_jump) and is_on_floor():
		velocity.y = jump_velocity
		move_and_slide()
func _physics_process(delta: float) -> void:
	if not is_multiplayer_authority(): return
	# Apply gravity to velocity
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Apply jumping
	#if Input.is_action_just_pressed(input_jump) and is_on_floor():
		#velocity.y = jump_velocity

	# Modify speed based on sprinting
	if Input.is_action_pressed(input_sprint):
			move_speed = sprint_speed
	else:
		move_speed = initial_speed

	# Apply desired movement to velocity
	var input_dir := Input.get_vector(input_left, input_right, input_forward, input_back)
	var move_dir := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	#print(move_dir)
	if move_dir:
		velocity.x = lerp(velocity.x, move_dir.x * move_speed, acceleration)
		velocity.z = lerp(velocity.z, move_dir.z * move_speed, acceleration)
	else:
		velocity.x = move_toward(velocity.x, 0, deceleration)
		velocity.z = move_toward(velocity.z, 0, deceleration)
	
	# Use velocity to actually move
	move_and_slide()


func rotate_look(rot_input : Vector2):
	look_rotation.x -= rot_input.y * look_speed
	look_rotation.x = clamp(look_rotation.x, deg_to_rad(-85), deg_to_rad(85))
	look_rotation.y -= rot_input.x * look_speed
	var current_scale: Vector3 = transform.basis.get_scale()
	transform.basis = Basis()
	rotate_y(look_rotation.y)
	head.transform.basis = Basis()
	head.rotate_x(look_rotation.x)
	transform.basis = transform.basis.scaled(current_scale)


func capture_mouse() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	mouse_captured = true

func release_mouse() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	mouse_captured = false

func _on_health_component_health_changed(current_health) -> void:
	Globals.player_info["health"] = current_health

func _on_health_component_sheild_changed(current_sheild) -> void:
	Globals.player_info["sheild"] = current_sheild


func _on_health_component_died(attacker_id) -> void:
	Network.killed_player.rpc(attacker_id)
	Globals.player_info["deaths"] += 1
	Globals.reset()
