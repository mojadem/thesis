extends Node

@export var npc_detector: Area3D

@onready var subtitle_manager: SubtitleManager = $SubtitleManager
@onready var stt_manager: SttManager = $SttManager
@onready var tts_manager: TtsManager = $TtsManager
@onready var model: NobodyWhoModel = $NobodyWhoModel

var current_npc: Npc
var current_response: String


func _ready() -> void:
	npc_detector.body_entered.connect(_on_body_entered)
	npc_detector.body_exited.connect(_on_body_exited)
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


func _on_transcribed(transcription: String) -> void:
	subtitle_manager.display_subtitle(transcription)
	current_npc.say(transcription)


func _on_responded(response: String) -> void:
	current_response = response
	tts_manager.start_synthesis(response)


func _on_synthesized(samples: PackedFloat32Array) -> void:
	current_npc.speak(samples)
	subtitle_manager.display_subtitle(current_response)
