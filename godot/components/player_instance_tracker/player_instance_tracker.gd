extends Node
class_name PlayerInstanceTracker

@export var player_spawner: Spawner

var player: Player

signal player_spawned


func _ready() -> void:
	player_spawner.spawned.connect(_on_player_spawned)


func _on_player_spawned(instance: Player) -> void:
	player = instance
	player_spawned.emit()
