extends Control

@export var world_scene: PackedScene

@onready var enter_button: Button = %EnterButton
@onready var quit_button: Button = %QuitButton


func _ready() -> void:
	enter_button.pressed.connect(_on_enter_button_pressed)
	quit_button.pressed.connect(_on_quit_button_pressed)


func _on_enter_button_pressed() -> void:
	get_tree().change_scene_to_packed(world_scene)


func _on_quit_button_pressed() -> void:
	get_tree().quit()
