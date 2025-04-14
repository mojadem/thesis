@tool
extends StaticBody3D

@export var map: Map
@export var player: Player

var time_accumulator := 0.0
var time_threshold := 1.0


func _process(delta: float) -> void:
	time_accumulator += delta
	if time_accumulator >= time_threshold:
		time_accumulator = 0.0
		_update_position()


func _update_position() -> void:
	if not map or not player:
		return

	var player_pos := player.global_position
	var map_pos_local := map.to_local(player_pos)
	var tree_pos_local := map.get_nearest_tree(map_pos_local)
	self.global_position = map.to_global(tree_pos_local)
