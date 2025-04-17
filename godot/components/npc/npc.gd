extends Area3D
class_name Npc

@export_file("*.md") var prompt_file: String
@export var speaker_id: int = 0

@onready var audio_buffer_player: AudioBufferPlayer = $AudioBufferPlayer


func get_prompt_text() -> String:
	var file := FileAccess.open(prompt_file, FileAccess.READ)
	return file.get_as_text()


func speak(audio: PackedFloat32Array) -> void:
	audio_buffer_player.set_buffer(audio)
