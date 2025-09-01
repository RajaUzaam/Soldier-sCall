extends Control

@export var MAX_CLIENTS: int = 2
@onready var ip = $Panel/VBoxContainer2/VBoxContainer/IP
@onready var port = $Panel/VBoxContainer2/VBoxContainer/PORT
@onready var username = $Panel/VBoxContainer2/VBoxContainer/USERNAME
@export var start_lobby: Control
@onready var connection_failed_screen = $Panel/connectionFailedScreen

func _ready() -> void:
	connection_failed_screen.hide()
	Network.network_ui = self

func _on_host_pressed() -> void:
	Network.username = username.text
	Network.start_host(port, MAX_CLIENTS)
	Network.start_lobby.start_lobby_server_authority(true)
	hide()
	start_lobby.show()


func _on_join_pressed() -> void:
	Network.start_lobby.start_lobby_server_authority(false)
	Network.username = username.text
	Network.start_client(ip, port)

func joining_successful() -> void:
	hide()
	start_lobby.show()

func _on_leave_pressed() -> void:
	Network.leave_game()


func _on_close_pressed() -> void:
	connection_failed_screen.hide()
