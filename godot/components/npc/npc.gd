extends CharacterBody3D
class_name Npc

@export_file("*.md") var prompt_file: String
@export var speaker_id: int = 0

@onready var audio_buffer_player: AudioBufferPlayer = $AudioBufferPlayer
@onready var chat: NobodyWhoChat = $NobodyWhoChat

signal responded(response: String)


func _ready() -> void:
	chat.start_worker()
	chat.system_prompt = get_prompt_text()
	chat.response_finished.connect(_on_response_finished)


func get_prompt_text() -> String:
	var file := FileAccess.open(prompt_file, FileAccess.READ)
	return file.get_as_text()


func say(text: String) -> void:
	if not chat.model_node:
		print("ERROR: NobodyWhoChat.model_node not initialized in Npc")

	chat.say(text)


func speak(audio: PackedFloat32Array) -> void:
	audio_buffer_player.set_buffer(audio)


func _on_response_finished(response: String) -> void:
	responded.emit(response)
