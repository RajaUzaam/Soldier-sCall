extends Control

const FPS_PLAYER_SCENE: PackedScene = preload("res://controller/FPS_Player.tscn")
var spawned_nodes: Node3D
var network_ui: Control
var player_infos: Dictionary = {}
var start_lobby: Control
var username
var game_started: bool = false


@rpc("call_local", "reliable")
func sync_players(players_dict: Dictionary) -> void:
	player_infos = players_dict
	if start_lobby:
		start_lobby.update_lobby(player_infos)

func start_host(port, MAX_CLIENTS) -> void:
	var peer: ENetMultiplayerPeer = ENetMultiplayerPeer.new()
	peer.create_server(int(port.text), MAX_CLIENTS, 2)
	multiplayer.multiplayer_peer = peer
	
	multiplayer.peer_connected.connect(on_player_connected)
	multiplayer.peer_disconnected.connect(on_player_disconnected)
	
	add_players(multiplayer.get_unique_id())
	add_player_info(multiplayer.get_unique_id(), username)
	add_player_to_game(multiplayer.get_unique_id())

func start_client(ip, port) -> void:
	var peer: ENetMultiplayerPeer = ENetMultiplayerPeer.new()
	peer.create_client(ip.text, int(port.text), 2)
	multiplayer.multiplayer_peer = peer
	
	multiplayer.connected_to_server.connect(connected_to_server)
	multiplayer.connection_failed.connect(connection_to_server_failed)
	multiplayer.server_disconnected.connect(server_disconnected)

func on_player_connected(id: int) -> void:
	if not game_started:
		add_players(id)
		add_player_to_game(id)
	else:
		multiplayer.multiplayer_peer.disconnect_peer(id)
		

func on_player_disconnected(id: int) -> void:
	del_player(id)
	del_player.rpc(id)

func connected_to_server() -> void:
	network_ui.joining_successful()
	add_player_info.rpc(multiplayer.get_unique_id(), username)
	add_player_to_game(multiplayer.get_unique_id())

func connection_to_server_failed() -> void:
	network_ui.connection_failed_screen.show()

func server_disconnected() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/lobby.tscn")

@rpc("any_peer", "reliable")
func add_player_info(peer_id, _username) -> void:
	player_infos[peer_id]["name"] = _username
	if multiplayer.is_server():
		rpc("sync_players", player_infos)
		sync_players(player_infos)

func add_player_to_game(peer_id) -> void:
	var fps_player: CharacterBody3D = FPS_PLAYER_SCENE.instantiate()
	fps_player.name = str(peer_id)
	spawned_nodes.add_child(fps_player)

func add_players(peer_id) -> void:
	player_infos[peer_id] = {}
	player_infos[peer_id]["id"] = str(peer_id)
	if multiplayer.is_server():
		rpc("sync_players", player_infos)
		sync_players(player_infos)
	
func leave_game() -> void:
	get_tree().paused = false
	del_player.rpc(multiplayer.get_unique_id())
	player_infos = {}
	get_tree().change_scene_to_file("res://scenes/lobby.tscn")


@rpc("any_peer", "reliable")
func del_player(peer_id: int) -> void:
	player_infos.erase(peer_id)
	if multiplayer.is_server():
		sync_players.rpc(player_infos)
	multiplayer.multiplayer_peer.disconnect_peer(peer_id)
	for player_to_del in spawned_nodes.get_children():
		if (player_to_del.name).to_int() == peer_id:
			player_to_del.queue_free()
			break
	

@rpc("call_local", "reliable")
func start_game() -> void:
	for update_player in spawned_nodes.get_children():
		update_player.update_player()
	game_started = true
	start_lobby.hide()
	get_tree().paused = false
		

@rpc("any_peer", "reliable")
func killed_player(attacker_id: int) -> void:
	if multiplayer.get_unique_id() == attacker_id:
		Globals.player_info["kills"] += 1
