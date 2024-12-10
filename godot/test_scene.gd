extends Node2D

@onready var tts_manager: TtsManager = $Managers/TtsManager
@onready var stt_manager: SttManager = $Managers/SttManager
@onready var llm: NobodyWhoPromptChat = $NobodyWho/NobodyWhoPromptChat
@onready var audio_recorder := $AudioRecorder
@onready var player: AudioBufferPlayer = $AudioBufferPlayer
@onready var label: Label = $Control/ScrollContainer/Label


func _ready() -> void:
	randomize()

	llm.sampler.seed = randi()

	audio_recorder.recorded.connect(_on_recorded)
	llm.responded.connect(_on_responded)
	llm.run()
	tts_manager.setup()
	stt_manager.setup()


func _on_recorded(recording: PackedVector2Array):
	print("recording samples:", recording.size())
	var samples := PackedFloat32Array(Array(recording).map(func(vector: Vector2): return vector.x))

	print("transcribing...")
	var transcription := stt_manager.transcribe(samples, AudioServer.get_mix_rate())
	print(transcription)

	label.text += "\n" + "Player: " + transcription

	print("generating...")

	transcription = llm.expand_text(transcription)
	llm.say(transcription)


func _on_responded(response: String):
	print(response)

	label.text += "\n" + "NPC: " + response

	print("synthesizing...")
	var audio := tts_manager.synthesize(response)

	player.set_buffer(audio)
