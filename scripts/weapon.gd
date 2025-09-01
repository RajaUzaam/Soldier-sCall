extends Node3D

var weapon_name: String
var weapon: AWeapon
const BULLET_DECAL: PackedScene = preload("res://scenes/butlletDecal.tscn")
var time_since_last_shot: float = 0
var weapon_scene: PackedScene
@onready var shootSound: AudioStreamPlayer3D =  $shootSound
@export var player_camera: Camera3D
@export var health_comp: HealthComponent
@onready var muzzle_flash: Node3D = $muzzleFlash

func _enter_tree() -> void:
	name = get_parent().get_parent().name
	set_multiplayer_authority(str(name).to_int())

func _ready() -> void:
	weapon = load("res://weapons/weapon_resources/pistolM.tscn").instantiate()
	weapon_name = "pistolM"

@rpc("any_peer", "reliable")
func load_weapon(load_weapon_name: String, peer_id: int) -> void:
	if peer_id != name.to_int(): return
	if weapon: weapon.queue_free()
	weapon_scene = load(Globals.weapons.get(load_weapon_name, ""))
	weapon = weapon_scene.instantiate()
	add_child(weapon)
	position = weapon.weapon_pos
	weapon.rotation_degrees = weapon.weapon_rot
	muzzle_flash.position = weapon.flash_pos
	time_since_last_shot = 0

func _input(event) -> void:
	if event is not InputEventKey: return
	if event.is_action_pressed("aim"):
		pass
	if event.is_action_pressed("W1"):
		weapon_name = "pistolM"
	elif event.is_action_pressed("W2"):
		weapon_name = "smgL"
	if is_multiplayer_authority():
		load_weapon.rpc(weapon_name, multiplayer.get_unique_id())
		load_weapon(weapon_name, multiplayer.get_unique_id())

func _physics_process(delta) -> void:
	if time_since_last_shot < weapon.fire_rate:
		time_since_last_shot += delta
		return
	if Input.is_action_pressed("shoot"):
		_attack(multiplayer.get_unique_id())
		time_since_last_shot = 0

@rpc()
func _attack_multiplayer(peer_id: int, result: Dictionary) -> void:
	if peer_id != name.to_int(): return
	shootSound.play()
	muzzle_flash.muzzleFlash()
	if result:
		_bullet_hole(result.get("position"), result.get("normal"))
		


func _attack(peer_id: int) -> void:
	if peer_id != name.to_int(): return
	if multiplayer.get_unique_id() == peer_id:
		if Globals.player_info["ammo"][weapon.weapon_type] <= 0: return
		else: Globals.player_info["ammo"][weapon.weapon_type] -= 1
	shootSound.play()
	muzzle_flash.muzzleFlash()
	var camera: Camera3D = player_camera
	var space_state = camera.get_world_3d().direct_space_state
	var screen_center: Vector2 = get_viewport().get_visible_rect().size / 2
	var origin = camera.project_ray_origin(screen_center)
	var end = origin + camera.project_ray_normal(screen_center) * 1000
	var query = PhysicsRayQueryParameters3D.create(origin, end)
	query.collide_with_bodies = true
	query.exclude = [self]
	var result = space_state.intersect_ray(query)
	_attack_multiplayer.rpc(peer_id, result)
	if result and result.get("collider").get_class() != "CharacterBody3D":
		_bullet_hole(result.get("position"), result.get("normal"))
	if (result.get("collider")).get_class() == "CharacterBody3D":
		var hit_player_id = ((result.get("collider")).name).to_int()
		take_damage.rpc(multiplayer.get_unique_id(), hit_player_id, weapon.damage)
		

func _bullet_hole(raycast_position: Vector3, normal: Vector3) -> void:
	var instance: Decal = BULLET_DECAL.instantiate()
	get_tree().root.add_child(instance)
	if normal != Vector3.UP and normal != Vector3.DOWN:
		instance.rotate_object_local(Vector3(1, 0, 0), 90)
	instance.global_position = raycast_position
	await get_tree().create_timer(2).timeout
	instance.queue_free()

@rpc()
func take_damage(attacker_id: int, peer_id: int, amount: int) -> void:
	if multiplayer.get_unique_id() == peer_id:
		health_comp.take_damage(attacker_id, amount)


func _on_fps_player_game_started() -> void:
	if is_multiplayer_authority():
		load_weapon.rpc(weapon_name, multiplayer.get_unique_id())
		load_weapon(weapon_name, multiplayer.get_unique_id())
