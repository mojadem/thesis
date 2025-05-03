extends Node
class_name ConversationManager

@onready var audio_recorder: AudioRecorder = $AudioRecorder
@onready var stt: Stt = $Stt
@onready var tts: Tts = $Tts
@onready var chat: NpcChat = $NpcChat
@onready var personality_generator: PersonalityGenerator = $PersonalityGenerator
@onready var subtitle_manager: SubtitleManager = $SubtitleManager
@onready var subtitles: Subtitles = $Subtitles

enum State { PREPARING_PERSONALITY, PREPARING_ICEBREAKER, READY, ACTIVE }
enum PipelineStep { IDLE, TRANSCRIBING, GENERATING, SYNTHESIZING, PLAYING }
var conversation_npc: Npc

var state := State.PREPARING_PERSONALITY
var pipeline_step := PipelineStep.IDLE

var icebreaker: String

signal conversation_ready
signal conversation_started
signal conversation_ended
signal pipeline_step_completed(step: PipelineStep, result: Variant)


func _ready() -> void:
	chat.model_node = Model
	personality_generator.model_node = Model

	GameEvents.npc_encountered.connect(set_npc)
	GameEvents.npc_abandoned.connect(unset_npc)
	personality_generator.response_finished.connect(_on_personality_response)
	chat.response_finished.connect(_on_chat_response)
	audio_recorder.recorded.connect(_advance_pipeline)
	stt.transcribed.connect(_advance_pipeline)
	tts.synthesized.connect(_advance_pipeline)

	start_workers()


func start_workers() -> void:
	personality_generator.start_worker()
	chat.start_worker()
	stt.start_worker()
	tts.start_worker()

	personality_generator.generate()


func set_npc(npc: Npc):
	assert(state == State.READY)
	assert(icebreaker != null)
	assert(conversation_npc == null)

	conversation_npc = npc
	conversation_npc.randomize_speaker()
	conversation_npc.audio_buffer_player.playback_finished.connect(_on_npc_audio_playback_finished)
	conversation_started.emit()

	print("conversation npc set: ", npc)
	_change_state(State.ACTIVE)
	pipeline_step = PipelineStep.GENERATING
	_advance_pipeline(icebreaker)


func unset_npc():
	assert(state == State.ACTIVE)
	assert(conversation_npc != null)

	conversation_npc = null
	conversation_ended.emit()
	subtitles.hide()

	print("conversation npc unset")
	_change_state(State.PREPARING_PERSONALITY)

	if pipeline_step == PipelineStep.GENERATING:
		print("currently generating, waiting for response")
		await chat.response_finished
		print("continuing")

	pipeline_step = PipelineStep.IDLE
	personality_generator.generate()


func _on_personality_response(response: String) -> void:
	assert(state == State.PREPARING_PERSONALITY)

	print("personality ready: ", response)
	_change_state(State.PREPARING_ICEBREAKER)

	chat.system_prompt = chat.get_prompt(response)
	chat.reset_context()
	chat.sampler.seed = randi()
	chat.say("Hi")


func _on_chat_response(response: String) -> void:
	match state:
		State.PREPARING_ICEBREAKER:
			print("icebreaker ready")
			icebreaker = response
			_change_state(State.READY)
			conversation_ready.emit()
		State.ACTIVE:
			_advance_pipeline(response)


func _on_npc_audio_playback_finished() -> void:
	_advance_pipeline(null)


func _change_state(to: State) -> void:
	print("changing state from ", state, " to ", to)
	state = to


func _advance_pipeline(step_result: Variant = null) -> void:
	if state != State.ACTIVE:
		print("ERROR: pipeline broken, skipping response")

	assert(conversation_npc != null)

	pipeline_step_completed.emit(pipeline_step, step_result)

	match pipeline_step:
		PipelineStep.IDLE:
			var recording := step_result as PackedVector2Array
			var samples := Stt.stereo_to_mono(recording)
			stt.start_transcribe(samples, AudioServer.get_input_mix_rate())
			pipeline_step = PipelineStep.TRANSCRIBING
			print("recording received, starting transcribe")
		PipelineStep.TRANSCRIBING:
			var transcription := step_result as String
			chat.say(transcription)
			subtitles.show()
			subtitles.set_text(transcription)
			pipeline_step = PipelineStep.GENERATING
			print("transcription received, starting generation")
			print("transcription: ", transcription)
		PipelineStep.GENERATING:
			var response := step_result as String
			tts.start_synthesis(response, conversation_npc.speaker_id)
			subtitles.hide()
			subtitles.set_text(response)
			pipeline_step = PipelineStep.SYNTHESIZING
			print("response received, starting synthesis")
			print("response: ", response)
		PipelineStep.SYNTHESIZING:
			var samples := step_result as PackedFloat32Array
			conversation_npc.speak(samples)
			subtitles.show()
			pipeline_step = PipelineStep.PLAYING
			print("synthesis received, playing now")
		PipelineStep.PLAYING:
			subtitles.hide()
			pipeline_step = PipelineStep.IDLE
			print("playback finished")
