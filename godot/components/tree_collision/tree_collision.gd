extends StaticBody3D

@export var map: Map

@onready var query_timer: Timer = $QueryTimer

var player: Player


func _ready() -> void:
	GameEvents.player_spawned.connect(_on_player_spawned)
	query_timer.timeout.connect(_on_query_timer_timeout)


func _on_player_spawned(instance: Player) -> void:
	player = instance
	query_timer.start()


func _on_query_timer_timeout() -> void:
	var tree_pos_local := map.get_nearest_tree(player.position)
	self.global_position = map.to_global(tree_pos_local)
