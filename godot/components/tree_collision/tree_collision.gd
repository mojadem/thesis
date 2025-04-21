extends StaticBody3D

@export var map: Map

@onready var pit: PlayerInstanceTracker = $PlayerInstanceTracker

var time_accumulator := 0.0
var time_threshold := 1.0


func _process(delta: float) -> void:
	time_accumulator += delta
	if time_accumulator >= time_threshold:
		time_accumulator = 0.0
		_update_position()


func _update_position() -> void:
	var tree_pos_local := map.get_nearest_tree(pit.player.position)
	self.global_position = map.to_global(tree_pos_local)
