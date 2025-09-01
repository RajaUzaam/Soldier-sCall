extends Control

@onready var players_infos: VBoxContainer = $Panel/Panel/VBoxContainer2/PlayersInfos
const PLAYER_INFO: PackedScene = preload("res://scenes/player_info.tscn")
var players_in_lobby: Array = []

func _ready() -> void:
	get_tree().paused = true
	Network.start_lobby = self

func start_lobby_server_authority(is_host: bool) -> void:
	if is_host:
		$Panel/Panel/VBoxContainer2/VBoxContainer/START.disabled = false
	else:
		$Panel/Panel/VBoxContainer2/VBoxContainer/START.disabled = true

func update_lobby(players: Dictionary) -> void:
	for player in players:
		if player in players_in_lobby:
			continue
		players_in_lobby.append(player)
		var player_info_scene: Label = PLAYER_INFO.instantiate()
		player_info_scene.text = str(player)
		players_infos.add_child(player_info_scene)


func _on_start_pressed() -> void:
	Network.start_game.rpc()


func _on_leave_pressed() -> void:
	Network.leave_game()
