extends Node3D

@export var spawn_distance := 5

@onready var map: Map = $Map
@onready var player_spawner: Spawner = $PlayerSpawner


func _ready() -> void:
	var spawn_point := map.get_random_vertex_with_distance(spawn_distance)
	player_spawner.spawn(spawn_point)
