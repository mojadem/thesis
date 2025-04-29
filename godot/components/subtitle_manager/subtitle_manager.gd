extends Control
class_name SubtitleManager

@onready var label: Label = $Label
@onready var label_bg: ColorRect = $Label/ColorRect


func set_text(text: String) -> void:
	label.text = text
