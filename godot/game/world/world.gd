@tool
extends Node3D

@export_tool_button("Generate", "Callable") var generate_action = generate

@export var params: MapParams
@export var palette_generator: ColorPaletteGenerator
@export var spawn_distance := 5

@onready var map: Map = %Map
@onready var player_spawner: Spawner = %PlayerSpawner
@onready var music_player: AudioStreamPlayer = $MusicPlayer
@onready var ambience_player: AudioStreamPlayer = $AudioStreamPlayer


func initialize() -> void:
	print("world generation started")
	generate()
	var spawn_point := map.get_random_vertex_with_distance(spawn_distance)
	var player: Player = player_spawner.spawn(spawn_point)
	player.player_look_at(map.get_peak_position())

	GameEvents.player_spawned.emit(player)
	GameEvents.world_generated.emit()
	GameEvents.prompt_requested.emit()

	music_player.toggle_on()
	ambience_player.play()


func generate() -> void:
	if not params:
		params = MapParams.new()

	if not palette_generator:
		palette_generator = ColorPaletteGenerator.new()

	var palette := palette_generator.generate()
	map.generate(params, palette)
