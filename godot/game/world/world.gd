extends Node3D

@export var spawn_distance := 5

@onready var music_player: AudioStreamPlayer = $MusicPlayer
@onready var map: Map = $Map
@onready var player_spawner: Spawner = $PlayerSpawner


func _ready() -> void:
	map.generate()
	var spawn_point := map.get_random_vertex_with_distance(spawn_distance)
	var player: Player = player_spawner.spawn(spawn_point)
	player.player_look_at(map.get_peak_position())
	music_player.toggle_on()
	GameEvents.prompt_requested.emit()
