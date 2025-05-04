extends Node

@export var world_scene: PackedScene

@onready var main_menu: Control = %MainMenu
@onready var loading_screen: Control = %LoadingScreen
@onready var pause_menu: Control = %PauseMenu

@onready var enter_button: Button = %EnterButton
@onready var quit_button: Button = %QuitButton
@onready var resume_button: Button = %ResumeButton
@onready var exit_button: Button = %ExitButton

@onready var music_player: AudioStreamPlayer = $MusicPlayer

var world: Node3D


func _ready() -> void:
	enter_button.pressed.connect(_on_enter_pressed)
	resume_button.pressed.connect(_on_resume_pressed)
	exit_button.pressed.connect(_on_exit_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	GameEvents.world_generated.connect(_on_world_generated)

	music_player.play()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		get_tree().paused = true
		pause_menu.show()
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _on_enter_pressed() -> void:
	main_menu.hide()
	loading_screen.show()
	music_player.stop()

	await get_tree().create_timer(0.1).timeout
	_initalize_world()


func _initalize_world() -> void:
	world = world_scene.instantiate()
	add_child(world)
	world.initialize()


func _on_world_generated() -> void:
	loading_screen.hide()


func _on_resume_pressed() -> void:
	pause_menu.hide()
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _on_exit_pressed() -> void:
	# get_child(.queue_free()
	get_child(-1).queue_free()
	get_tree().paused = false
	pause_menu.hide()
	main_menu.show()
	music_player.play()


func _on_quit_pressed() -> void:
	get_tree().quit()
