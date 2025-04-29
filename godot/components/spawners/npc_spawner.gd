extends Node

@export var conversation_manager: ConversationManager
@export var map: Map

@onready var pit: PlayerInstanceTracker = $PlayerInstanceTracker
@onready var spawner: Spawner = $Spawner
@onready var query_timer: Timer = $QueryTimer

# TODO: reimplement cooldown
# @onready var cooldown_timer: Timer = $CooldownTimer

var instance: Npc


func _ready() -> void:
	conversation_manager.conversation_ready.connect(_on_conversation_ready)
	conversation_manager.conversation_ended.connect(_on_conversation_ended)
	query_timer.timeout.connect(_on_query_timeout)
	# cooldown_timer.timeout.connect(_on_cooldown_timeout)


func _on_conversation_ready() -> void:
	assert(pit.player != null)
	_spawn_npc()


func _on_conversation_ended() -> void:
	query_timer.stop()

	instance.despawn()
	instance = null
	# cooldown_timer.start()


func _on_query_timeout() -> void:
	if not instance:
		return

	var spawn_point := map.get_nearest_empty_spawn_point(pit.player.position)
	if spawn_point != instance.position:
		instance.despawn()
		_spawn_npc()


# func _on_cooldown_timeout() -> void:
# 	_spawn_npc()
# 	query_timer.start()


func _spawn_npc():
	var spawn_pos := map.get_nearest_empty_spawn_point(pit.player.position)
	instance = spawner.spawn(spawn_pos)
	query_timer.start()
