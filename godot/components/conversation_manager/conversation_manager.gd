extends Node
class_name ConversationManager

@onready var audio_recorder: AudioRecorder = $AudioRecorder
@onready var stt: Stt = $Stt
@onready var tts: Tts = $Tts
@onready var chat: NobodyWhoChat = $NpcChat
@onready var unique_chat: NobodyWhoChat = $UniqueNpcChat
@onready var subtitles: Subtitles = $Subtitles

enum State { WARMING_UP, AWAITING_PROMPT, GENERATING_ICEBREAKER, READY, ACTIVE, ACTIVE_UNIQUE }
enum PipelineStep { IDLE, TRANSCRIBING, GENERATING, SYNTHESIZING, PLAYING }
var conversation_npc: Npc

var state := State.WARMING_UP
var pipeline_step := PipelineStep.IDLE

var icebreaker: String

signal conversation_ready
signal pipeline_step_completed(pipeline_step: PipelineStep, step_result: Variant)


func _ready() -> void:
	chat.model_node = Model
	unique_chat.model_node = Model

	GameEvents.conversation_started.connect(set_npc)
	GameEvents.conversation_ended.connect(unset_npc)
	GameEvents.prompt_prepared.connect(_on_prompt_prepared)
	chat.response_finished.connect(_on_chat_response)
	unique_chat.response_finished.connect(_advance_pipeline)
	audio_recorder.recorded.connect(_on_audio_recorded)
	stt.transcribed.connect(_advance_pipeline)
	tts.synthesized.connect(_advance_pipeline)

	start_workers()


func start_workers() -> void:
	chat.start_worker()
	unique_chat.start_worker()
	stt.start_worker()
	tts.start_worker()

	chat.say("")


func set_npc(npc: Npc):
	print("conversation npc set: ", npc)
	conversation_npc = npc
	conversation_npc.audio_buffer_player.playback_finished.connect(_on_npc_audio_playback_finished)

	if npc.is_in_group("unique_npc"):
		print("unique npc encountered")
		pipeline_step = PipelineStep.IDLE
		unique_chat.system_prompt = npc.prompt
		unique_chat.reset_context()

		_change_state(State.ACTIVE_UNIQUE)
	else:
		conversation_npc.randomize_speaker()

		pipeline_step = PipelineStep.GENERATING
		_change_state(State.ACTIVE)
		_advance_pipeline(icebreaker)


func unset_npc():
	assert(conversation_npc != null)

	conversation_npc.audio_buffer_player.playback_finished.disconnect(
		_on_npc_audio_playback_finished
	)
	conversation_npc = null
	subtitles.hide()

	print("conversation npc unset")
	_change_state(State.AWAITING_PROMPT)

	if pipeline_step == PipelineStep.GENERATING:
		print("currently generating, waiting for response")
		await chat.response_finished
		print("continuing")

	pipeline_step = PipelineStep.IDLE
	GameEvents.prompt_requested.emit()


func _on_prompt_prepared(prompt: String) -> void:
	if state == State.WARMING_UP:
		await chat.response_finished

	if state != State.AWAITING_PROMPT:
		return

	_change_state(State.GENERATING_ICEBREAKER)

	chat.system_prompt = prompt
	chat.reset_context()

	chat.say(["Hey", "Hi", "Hello", ""].pick_random())


func _on_chat_response(response: String) -> void:
	match state:
		State.WARMING_UP:
			_change_state(State.AWAITING_PROMPT)
		State.GENERATING_ICEBREAKER:
			print("icebreaker ready")
			icebreaker = response
			_change_state(State.READY)
			conversation_ready.emit()
		State.ACTIVE:
			_advance_pipeline(response)


func _on_audio_recorded(recording: PackedVector2Array) -> void:
	if state != State.ACTIVE and state != State.ACTIVE_UNIQUE:
		return

	if pipeline_step != PipelineStep.IDLE:
		return

	_advance_pipeline(recording)


func _on_npc_audio_playback_finished() -> void:
	_advance_pipeline(null)


func _change_state(to: State) -> void:
	print("changing state from ", state, " to ", to)
	state = to


func _advance_pipeline(step_result: Variant = null) -> void:
	if state != State.ACTIVE and state != State.ACTIVE_UNIQUE:
		print("ERROR: pipeline broken, skipping response")
		print(step_result)
		return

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
			_get_current_chat().say(transcription)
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


func _get_current_chat() -> Variant:
	if not conversation_npc:
		return null

	if conversation_npc.is_in_group("unique_npc"):
		return unique_chat

	return chat
