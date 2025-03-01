extends Node3D

@export var map: Map
@export var sun_origin: Node3D
@export var player: PackedScene


func _ready() -> void:
	var player_instance: Node3D = player.instantiate()
	add_child(player_instance)

	var spawn_pos = map.get_random_vertex_with_distance(5) + map.get_map_origin()
	spawn_pos.y += 1
	player_instance.position = spawn_pos

	var peak_pos = map.get_peak_position() + map.get_map_origin()
	peak_pos.y = 0
	player_instance.look_at(peak_pos)

	sun_origin.look_at(sun_origin.position - player_instance.basis.z)
