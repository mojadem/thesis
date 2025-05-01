extends Node

@export_file("*.tscn") var main_menu_file

@onready var world: Node3D = $World
@onready var pause_menu: Control = $PauseMenu
@onready var resume_button: Button = %ResumeButton
@onready var exit_button: Button = %ExitButton


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

	resume_button.pressed.connect(_on_resume_pressed)
	exit_button.pressed.connect(_on_exit_pressed)


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		get_tree().paused = true
		pause_menu.show()
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _on_resume_pressed() -> void:
	pause_menu.hide()
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _on_exit_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(main_menu_file)
