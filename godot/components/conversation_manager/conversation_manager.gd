extends Node

@onready var subtitle_manager: SubtitleManager = $SubtitleManager
@onready var stt_manager: SttManager = $SttManager


func _ready() -> void:
	stt_manager.transcribed.connect(_on_transcribed)


func _on_transcribed(transcription: String) -> void:
	subtitle_manager.display_subtitle(transcription)
