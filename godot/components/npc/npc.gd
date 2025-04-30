@tool
extends Area3D
class_name Npc

const MAX_SPEAKER_ID := 903

@export_tool_button("Play Spawn Animation", "Callable") var spawn_action = create_spawn_tween
@export_tool_button("Play Despawn Animation", "Callable") var despawn_action = create_despawn_tween

@export_file("*.md") var prompt_file: String
@export var speaker_id := 0

@onready var audio_buffer_player: AudioBufferPlayer = $AudioBufferPlayer
@onready var mesh: MeshInstance3D = $MeshInstance3D


func _ready() -> void:
	mesh.scale = Vector3.ZERO
	create_spawn_tween()


func randomize_speaker() -> void:
	speaker_id = randi_range(0, MAX_SPEAKER_ID)


func despawn() -> void:
	set_deferred("monitorable", false)
	var tween := create_despawn_tween()
	tween.tween_callback(queue_free)


func create_spawn_tween() -> Tween:
	var tween = get_tree().create_tween()
	tween.tween_property(mesh, "scale", Vector3.ONE, 1).set_ease(Tween.EASE_OUT).set_trans(
		Tween.TRANS_ELASTIC
	)

	return tween


func create_despawn_tween() -> Tween:
	var tween = get_tree().create_tween()
	tween.tween_property(mesh, "scale", Vector3.ZERO, 1).set_ease(Tween.EASE_IN).set_trans(
		Tween.TRANS_ELASTIC
	)

	return tween


func get_prompt_text() -> String:
	var file := FileAccess.open(prompt_file, FileAccess.READ)
	return file.get_as_text()


func speak(audio: PackedFloat32Array) -> void:
	audio_buffer_player.set_buffer(audio)
