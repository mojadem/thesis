extends Node

@export var npc_detector: Area3D

@onready var subtitle_manager: SubtitleManager = $SubtitleManager
@onready var audio_recorder: AudioRecorder = $AudioRecorder
@onready var stt_manager: SttManager = $SttManager
@onready var tts_manager: TtsManager = $TtsManager
@onready var model: NobodyWhoModel = $NobodyWhoModel

var current_npc: Npc  # this corresponds to the current NPC in range
var conversation_npc: Npc  # this corresponds to the current NPC in conversation
var current_response: String


func _ready() -> void:
	npc_detector.body_entered.connect(_on_body_entered)
	npc_detector.body_exited.connect(_on_body_exited)
	audio_recorder.recorded.connect(_on_recorded)
	stt_manager.transcribed.connect(_on_transcribed)
	tts_manager.synthesized.connect(_on_synthesized)


func _on_body_entered(body: Node3D) -> void:
	var npc := body as Npc
	if not npc:
		return

	if current_npc:
		print("ERROR: encountered a second NPC in ConversationManager")

	current_npc = npc
	current_npc.responded.connect(_on_responded)


func _on_body_exited(body: Node3D) -> void:
	var npc := body as Npc
	if not npc:
		return

	assert(npc == current_npc, "ERROR: npc and current_npc is out of sync in ConversationManager")
	current_npc.responded.disconnect(_on_responded)
	current_npc = null


func _on_recorded(recording: PackedVector2Array, sample_rate: float) -> void:
	if not current_npc:
		return

	start_conversation()
	var samples := SttManager.stereo_to_mono(recording)
	stt_manager.start_transcribe(samples, sample_rate)


func _on_transcribed(transcription: String) -> void:
	subtitle_manager.show_subtitle(transcription)
	conversation_npc.say(transcription)


func _on_responded(response: String) -> void:
	current_response = response
	tts_manager.start_synthesis(response)


# TODO: split respone into sentences to synthesize each one
func _on_synthesized(samples: PackedFloat32Array) -> void:
	conversation_npc.speak(samples)
	conversation_npc.audio_buffer_player.playback_finished.connect(_on_npc_audio_playback_finished)
	subtitle_manager.show_subtitle(current_response)


func _on_npc_audio_playback_finished() -> void:
	conversation_npc.audio_buffer_player.playback_finished.disconnect(
		_on_npc_audio_playback_finished
	)
	subtitle_manager.hide_subtitle()
	end_conversation()


func start_conversation() -> void:
	conversation_npc = current_npc


func end_conversation() -> void:
	conversation_npc = null
