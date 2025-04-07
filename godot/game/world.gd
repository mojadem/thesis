extends Node3D

@export var player: PackedScene
@export var npc: PackedScene

@onready var map: Map = $Map
@onready var sun_origin: Node3D = $SunOrigin
@onready var conversation_manager: ConversationManager = $ConversationManager
@onready var model: NobodyWhoModel = $NobodyWhoModel

var spawn_distance := 1
var npc_at_peak := true


func _ready() -> void:
	var player_instance: Node3D = player.instantiate()
	add_child(player_instance)
	conversation_manager.set_player(player_instance)

	var spawn_pos := map.get_random_vertex_with_distance(1) + map.get_map_origin()
	spawn_pos.y += 10
	player_instance.position = spawn_pos

	var peak_pos := map.get_peak_position() + map.get_map_origin()
	# peak_pos.y = 0
	# player_instance.look_at(peak_pos)

	sun_origin.look_at(sun_origin.position - player_instance.basis.z)

	var npc_spawn_pos: Vector3
	if npc_at_peak:
		npc_spawn_pos = peak_pos
	else:
		spawn_pos.y = 0
		var to_peak := peak_pos - spawn_pos
		to_peak = to_peak.limit_length(5)
		npc_spawn_pos = spawn_pos + to_peak - map.get_map_origin()
		npc_spawn_pos.y = map.get_height(Vector2(npc_spawn_pos.x, npc_spawn_pos.z))
		npc_spawn_pos += map.get_map_origin()

	var npc_instance: Node3D = npc.instantiate()
	add_child(npc_instance)
	npc_instance.set_model(model)
	npc_instance.position = npc_spawn_pos
