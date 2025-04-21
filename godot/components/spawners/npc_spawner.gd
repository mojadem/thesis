extends Node

@onready var pit: PlayerInstanceTracker = $PlayerInstanceTracker
@onready var spawner: Spawner = $Spawner
@onready var timer: Timer = $SpawnTimer

var current_npc_pos: Vector3
var map: Map


func _ready() -> void:
	ConversationManager.npc_removed.connect(_on_npc_removed)
	timer.timeout.connect(_on_timeout)


func _on_timeout() -> void:
	current_npc_pos = map.spawn_npc(pit.player.position)
	spawner.spawn(current_npc_pos)


func _on_npc_removed() -> void:
	map.despawn_npc(current_npc_pos)
	spawner.despawn()
