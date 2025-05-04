extends Node

@export var conversation_manager: ConversationManager
@export var map: Map

@onready var spawner: Spawner = $Spawner
@onready var query_timer: Timer = $QueryTimer
@onready var cooldown_timer: Timer = $CooldownTimer

var player: Player
var npc: Npc
var ready_to_spawn := false


func _ready() -> void:
	GameEvents.player_spawned.connect(_on_player_spawned)
	GameEvents.world_generated.connect(_on_world_generated)

	GameEvents.conversation_started.connect(_on_conversation_started)
	GameEvents.conversation_ended.connect(_on_conversation_ended)

	cooldown_timer.timeout.connect(_on_cooldown_timeout)
	query_timer.timeout.connect(_on_query_timeout)
	conversation_manager.conversation_ready.connect(_on_conversation_ready)

	spawner.map = map


func _on_player_spawned(instance: Player) -> void:
	player = instance


func _on_world_generated() -> void:
	cooldown_timer.start()


func _on_conversation_started(npc: Npc) -> void:
	query_timer.stop()

	if npc.is_in_group("unique_npc"):
		_despawn_npc()


func _on_conversation_ended() -> void:
	print("despawning npc")
	_despawn_npc()
	cooldown_timer.start()
	ready_to_spawn = false


func _on_query_timeout() -> void:
	assert(npc != null)

	var spawn_point := map.get_nearest_empty_spawn_point(player.position)
	if spawn_point != npc.position:
		npc.despawn()
		print("moving npc")
		_spawn_npc()


func _on_conversation_ready() -> void:
	if not ready_to_spawn:
		await cooldown_timer.timeout

	print("spawning new npc")
	_spawn_npc()
	query_timer.start()


func _on_cooldown_timeout() -> void:
	if ready_to_spawn:
		return

	print("ready to spawn npc")
	ready_to_spawn = true


func _spawn_npc():
	print("spawning npc")
	var spawn_pos := map.get_nearest_empty_spawn_point(player.position)
	npc = spawner.spawn(spawn_pos)


func _despawn_npc():
	if npc:
		npc.despawn()
		npc = null
