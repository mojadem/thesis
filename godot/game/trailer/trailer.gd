extends Node3D

@onready var map: Map = $Map
@onready var map_2: Map = $Map2

@onready var chat_1: NobodyWhoChat = $Chat1
@onready var chat_2: NobodyWhoChat = $Chat2
@onready var npc_1: Npc = $Scene/Npc1
@onready var npc_2: Npc = $Scene/Npc2
@onready var tts: Tts = $Tts
@onready var scene: Node3D = $Scene

var is_chat_1_speaking := false
var is_chat_2_speaking := false


func _ready() -> void:
	map.generate()
	map_2.generate()
	scene.position = map.get_peak_position()

	chat_1.model_node = Model
	chat_2.model_node = Model

	chat_1.system_prompt = read_file(npc_1.prompt_file)
	chat_2.system_prompt = read_file(npc_2.prompt_file)

	chat_1.sampler.seed = randi()
	chat_2.sampler.seed = randi()

	chat_1.response_finished.connect(_on_chat_1_response)
	chat_2.response_finished.connect(_on_chat_2_response)

	chat_1.start_worker()
	chat_2.start_worker()
	tts.start_worker()

	chat_1.say("Hi")


func _on_chat_1_response(response: String) -> void:
	print("got chat 1 response: ", response)
	tts.start_synthesis(response, npc_1.speaker_id)
	var samples: PackedFloat32Array = await tts.synthesized
	print("got chat 1 synthesis")

	if is_chat_2_speaking:
		print("waiting for chat 2 to finish speaking")
		await npc_2.audio_buffer_player.playback_finished
		is_chat_2_speaking = false
		print("waiting done, chat 2 finished speaking")

	is_chat_1_speaking = true
	print("chat 1 speaking now")
	npc_1.speak(samples)
	print("response sent to chat 2")
	chat_2.say(response)

	await npc_1.audio_buffer_player.playback_finished
	is_chat_1_speaking = false
	print("chat 1 finished speaking")


func _on_chat_2_response(response: String) -> void:
	print("got chat 2 response: ", response)
	tts.start_synthesis(response, npc_2.speaker_id)
	var samples: PackedFloat32Array = await tts.synthesized
	print("got chat 2 synthesis")

	if is_chat_1_speaking:
		print("waiting for chat 1 to finish speaking")
		await npc_1.audio_buffer_player.playback_finished
		is_chat_1_speaking = false
		print("waiting done, chat 1 finished speaking")

	is_chat_2_speaking = true
	print("chat 2 speaking now")
	npc_2.speak(samples)
	print("response sent to chat 1")
	chat_1.say(response)

	await npc_2.audio_buffer_player.playback_finished
	is_chat_2_speaking = false
	print("chat 2 done speaking")


func read_file(file_path: String) -> String:
	var file := FileAccess.open(file_path, FileAccess.READ)
	return file.get_as_text()
