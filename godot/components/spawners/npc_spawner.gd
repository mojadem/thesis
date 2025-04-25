extends Node

@export var map: Map

@onready var pit: PlayerInstanceTracker = $PlayerInstanceTracker
@onready var spawner: Spawner = $Spawner
@onready var query_timer: Timer = $QueryTimer
@onready var cooldown_timer: Timer = $CooldownTimer


func _ready() -> void:
	pit.player_spawned.connect(_on_player_spawned)
	query_timer.timeout.connect(_on_query_timeout)
	cooldown_timer.timeout.connect(_on_cooldown_timeout)
	ConversationManager.npc_removed.connect(_on_npc_removed)


func _on_player_spawned() -> void:
	_spawn_npc()
	query_timer.start()


func _on_query_timeout() -> void:
	if not spawner.instance:
		return

	var spawn_point := map.get_nearest_empty_spawn_point(pit.player.position)
	if spawn_point != spawner.instance.position:
		var instance: Npc = spawner.instance
		instance.despawn()
		_spawn_npc()


func _on_cooldown_timeout() -> void:
	_spawn_npc()
	query_timer.start()


func _on_npc_removed() -> void:
	query_timer.stop()

	var instance: Npc = spawner.instance
	instance.despawn()
	cooldown_timer.start()


func _spawn_npc():
	var spawn_pos := map.get_nearest_empty_spawn_point(pit.player.position)
	spawner.spawn(spawn_pos)
