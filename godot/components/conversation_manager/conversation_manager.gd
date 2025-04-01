extends Node
class_name ConversationManager

@onready var subtitle_manager: SubtitleManager = $SubtitleManager
@onready var audio_recorder: AudioRecorder = $AudioRecorder
@onready var stt_manager: SttManager = $SttManager
@onready var tts_manager: TtsManager = $TtsManager

var current_npc: Npc


func _ready() -> void:
	audio_recorder.recorded.connect(_on_recorded)


func set_player(player: Player) -> void:
	player.npc_detector.body_entered.connect(_on_body_entered)
	player.npc_detector.body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node3D) -> void:
	var npc := body as Npc
	if not npc:
		return

	if current_npc:
		print("ERROR: encountered a second NPC in ConversationManager")

	current_npc = npc


func _on_body_exited(body: Node3D) -> void:
	var npc := body as Npc
	if not npc:
		return

	assert(npc == current_npc, "ERROR: npc and current_npc is out of sync in ConversationManager")
	current_npc = null


func _on_recorded(recording: PackedVector2Array, sample_rate: float) -> void:
	if not current_npc:
		return

	var samples := SttManager.stereo_to_mono(recording)
	stt_manager.start_transcribe(samples, sample_rate)
	print("recording received, starting conversation")
	conversation()


func conversation():
	var npc := current_npc

	var transcription: String = await stt_manager.transcribed
	print("transcription:", transcription)
	subtitle_manager.show_subtitle(transcription)
	npc.say(transcription)

	var response: String = await npc.responded
	print("response:", response)
	tts_manager.start_synthesis(response, npc.speaker_id)

	var samples: PackedFloat32Array = await tts_manager.synthesized
	print("speech synthesized, playing now")
	# TODO: split response into sentences to synthesize each one
	subtitle_manager.show_subtitle(response)
	npc.speak(samples)
	await npc.audio_buffer_player.playback_finished
	# TODO: better handle the delay between playback_finished and audio end
	await get_tree().create_timer(1.0).timeout
	subtitle_manager.hide_subtitle()
