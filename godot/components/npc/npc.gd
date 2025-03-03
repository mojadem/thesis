extends CharacterBody3D
class_name Npc

@export var speaker_id: int = 0

@onready var audio_buffer_player: AudioBufferPlayer = $AudioBufferPlayer
@onready var tts_manager: TtsManager = $TtsManager


func say(audio: PackedFloat32Array) -> void:
	audio_buffer_player.set_buffer(audio)
