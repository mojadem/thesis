extends Node

@export var npc_detector: Area3D

@onready var subtitle_manager: SubtitleManager = $SubtitleManager
@onready var stt_manager: SttManager = $SttManager

var current_npc: Npc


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
