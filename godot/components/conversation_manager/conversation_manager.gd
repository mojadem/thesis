extends Node

@onready var audio_recorder: AudioRecorder = $AudioRecorder
@onready var stt_manager: SttManager = $SttManager
@onready var tts_manager: TtsManager = $TtsManager
@onready var chat: NpcChat = $NpcChat
@onready var personality_generator: PersonalityGenerator = $PersonalityGenerator
@onready var subtitle_manager: SubtitleManager = $SubtitleManager

var current_npc: Npc

signal npc_removed


func _ready() -> void:
	audio_recorder.recorded.connect(_on_recorded)
	personality_generator.start_worker()
	chat.start_worker()

	personality_generator.generate(2)


func set_npc(npc: Npc):
	if current_npc:
		print("ERROR: encountered a second NPC in ConversationManager")

	current_npc = npc

	print("ConversationManager: set npc")
	var personality = personality_generator.get_personality()
	if not personality:
		print("ERROR: no personality ready")

	print(personality)
	chat.system_prompt = chat.get_prompt(personality)
	chat.reset_context()


func remove_npc(npc: Npc):
	assert(npc == current_npc, "ERROR: npc and current_npc is out of sync in ConversationManager")
	current_npc = null

	print("ConversationManager: unset npc")
	personality_generator.generate()
	npc_removed.emit()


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
	chat.say(transcription)

	var response: String = await chat.response_finished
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


func get_file_text(file_path: String) -> String:
	var file := FileAccess.open(file_path, FileAccess.READ)
	return file.get_as_text()
