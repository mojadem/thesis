extends Node

@export var conversation_manager: ConversationManager
@export var map: Map

@onready var pit: PlayerInstanceTracker = $PlayerInstanceTracker
@onready var spawner: Spawner = $Spawner
@onready var query_timer: Timer = $QueryTimer
@onready var cooldown_timer: Timer = $CooldownTimer

var instance: Npc
var ready_to_spawn := false


func _ready() -> void:
	GameEvents.conversation_started.connect(_on_conversation_started)
	GameEvents.conversation_ended.connect(_on_conversation_ended)
	query_timer.timeout.connect(_on_query_timeout)
	conversation_manager.conversation_ready.connect(_on_conversation_ready)
	cooldown_timer.timeout.connect(_on_cooldown_timeout)

	cooldown_timer.start()


func _on_conversation_started(_npc: Npc) -> void:
	query_timer.stop()


func _on_conversation_ended() -> void:
	print("despawning npc")
	instance.despawn()
	instance = null
	cooldown_timer.start()
	ready_to_spawn = false


func _on_query_timeout() -> void:
	assert(instance != null)

	var spawn_point := map.get_nearest_empty_spawn_point(pit.player.position)
	if spawn_point != instance.position:
		instance.despawn()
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
	var spawn_pos := map.get_nearest_empty_spawn_point(pit.player.position)
	instance = spawner.spawn(spawn_pos)
