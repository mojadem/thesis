extends Control
class_name SubtitleManager

@onready var label: Label = $Label


func display_subtitle(text: String) -> void:
	label.text = text
