extends Control
class_name SubtitleManager

@onready var label: Label = $Label
@onready var label_bg: ColorRect = $Label/ColorRect


func show_subtitle(text: String) -> void:
	label.text = text
	label_bg.show()


func hide_subtitle() -> void:
	label.text = ""
	label_bg.hide()
