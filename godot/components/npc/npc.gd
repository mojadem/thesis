extends CharacterBody3D
class_name Npc

@onready var audio_buffer_player: AudioBufferPlayer = $AudioBufferPlayer
@onready var tts_manager: TtsManager = $TtsManager


func _ready() -> void:
	tts_manager.setup()


func say(text: String) -> void:
	var audio := tts_manager.synthesize(text)
	audio_buffer_player.set_buffer(audio)
