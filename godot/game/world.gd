extends Node3D

@export var map: Map
@export var sun_origin: Node3D
@export var player: PackedScene
@export var npc: PackedScene


func _ready() -> void:
	var player_instance: Node3D = player.instantiate()
	add_child(player_instance)

	var spawn_pos := map.get_random_vertex_with_distance(5) + map.get_map_origin()
	player_instance.position = spawn_pos

	var peak_pos := map.get_peak_position() + map.get_map_origin()
	peak_pos.y = 0
	player_instance.look_at(peak_pos)

	sun_origin.look_at(sun_origin.position - player_instance.basis.z)

	var to_peak := peak_pos - spawn_pos
	to_peak = to_peak.limit_length(5)
	var npc_spawn_pos := spawn_pos + to_peak
	npc_spawn_pos.y = map.get_height(Vector2(npc_spawn_pos.x, npc_spawn_pos.z))
	var npc_instance: Node3D = npc.instantiate()
	add_child(npc_instance)
	npc_instance.position = npc_spawn_pos
