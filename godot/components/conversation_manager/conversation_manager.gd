extends Node

@onready var subtitle_manager: SubtitleManager = $SubtitleManager
@onready var stt_manager: SttManager = $SttManager


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	stt_manager.transcribed.connect(_on_transcribed)


func _on_transcribed(transcription: String) -> void:
	subtitle_manager.display_subtitle(transcription)
