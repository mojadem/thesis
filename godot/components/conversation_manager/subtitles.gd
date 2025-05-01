extends Control
class_name SubtitleManager

@onready var label: Label = $Label


func set_text(text: String) -> void:
	label.text = text
