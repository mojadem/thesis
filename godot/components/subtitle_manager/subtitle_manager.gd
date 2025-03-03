extends Control
class_name SubtitleManager

@onready var label: Label = $Label
@onready var timer: Timer = $Timer


func _ready() -> void:
	timer.timeout.connect(_on_timeout)


func display_subtitle(text: String) -> void:
	if not timer.is_stopped():
		timer.stop()

	label.text = text
	timer.start()


func _on_timeout() -> void:
	label.text = ""
