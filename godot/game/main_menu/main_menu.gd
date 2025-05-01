extends Control

@export_file("*.tscn") var main_file

@onready var enter_button: Button = %EnterButton
@onready var quit_button: Button = %QuitButton


func _ready() -> void:
	enter_button.pressed.connect(_on_enter_button_pressed)
	quit_button.pressed.connect(_on_quit_button_pressed)


func _on_enter_button_pressed() -> void:
	get_tree().change_scene_to_file(main_file)


func _on_quit_button_pressed() -> void:
	get_tree().quit()
