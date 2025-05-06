extends Node

@export var world_scene: PackedScene

@onready var music_player: AudioStreamPlayer = $MusicPlayer
@onready var ui: Control = $UI

var world: Node3D


func _ready() -> void:
	ui.game_entered.connect(_on_game_entered)
	ui.game_exited.connect(_on_game_exited)
	ui.game_paused.connect(_on_game_paused)
	ui.game_unpaused.connect(_on_game_unpaused)

	music_player.play()


func _on_game_entered() -> void:
	music_player.stop()

	await get_tree().create_timer(0.1).timeout
	_initalize_world()


func _initalize_world() -> void:
	world = world_scene.instantiate()
	add_child(world)
	world.initialize()


func _on_game_exited() -> void:
	world.queue_free()
	music_player.play()


func _on_game_paused() -> void:
	get_tree().paused = true


func _on_game_unpaused() -> void:
	get_tree().paused = false
	# TODO: when adding back mouse / keyboard support
	# Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
