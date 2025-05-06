extends Control
class_name Subtitles

@onready var label: Label = $Label


func set_text(text: String) -> void:
	label.text = text
