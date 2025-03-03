extends Node

@export var npc_detector: Area3D

@onready var subtitle_manager: SubtitleManager = $SubtitleManager
@onready var stt_manager: SttManager = $SttManager
@onready var tts_manager: TtsManager = $TtsManager

var current_npc: Npc
var current_response: String


func _ready() -> void:
	npc_detector.body_entered.connect(_on_body_entered)
	npc_detector.body_exited.connect(_on_body_exited)
	stt_manager.transcribed.connect(_on_transcribed)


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


func _on_transcribed(transcription: String) -> void:
	subtitle_manager.display_subtitle(transcription)
	_on_responded(transcription)


func _on_responded(response: String) -> void:
	current_response = response
	var samples := tts_manager.synthesize(response)
	_on_synthesized(samples)


func _on_synthesized(samples: PackedFloat32Array) -> void:
	current_npc.say(samples)
	subtitle_manager.display_subtitle(current_response)
