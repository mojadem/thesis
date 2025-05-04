@tool
extends Node3D

@export_tool_button("Generate", "Callable") var generate_action = generate
@export_tool_button("Assign Palette", "Callable") var assign_palette_action = _assign_palette

@export var params: MapParams
@export var palette_generator: ColorPaletteGenerator
@export var spawn_distance := 5

@onready var world_environment: WorldEnvironment = $WorldEnvironment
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

	map.generate(params)
	_assign_palette()


func _assign_palette() -> void:
	var palette = palette_generator.generate()
	world_environment.environment = world_environment.environment.duplicate()
	world_environment.environment.background_color = palette.sky_color
	map.assign_palette(palette)
