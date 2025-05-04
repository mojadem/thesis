@tool
extends Area3D
class_name Npc

const MAX_SPEAKER_ID := 903

@export_tool_button("Play Spawn Animation", "Callable") var spawn_action = _create_spawn_tween
@export_tool_button("Play Despawn Animation", "Callable") var despawn_action = _create_despawn_tween
@export_tool_button("Play Spawn Sound", "Callable") var spawn_sound_action = _play_spawn_sound

@export var speaker_id := 0
@export var spawn_sound_pitch_variation := 0.1

@onready var mesh: MeshInstance3D = $MeshInstance3D
@onready var audio_buffer_player: AudioBufferPlayer = $AudioBufferPlayer
@onready var spawn_sound: AudioStreamPlayer3D = $SpawnSound

var prompt: String

signal despawned


func _ready() -> void:
	mesh.scale = Vector3.ZERO
	_create_spawn_tween()
	_play_spawn_sound()


func randomize_speaker() -> void:
	speaker_id = randi_range(0, MAX_SPEAKER_ID)


func despawn() -> Tween:
	set_deferred("monitorable", false)
	var tween := _create_despawn_tween()
	tween.tween_callback(queue_free)

	return tween


func speak(audio: PackedFloat32Array) -> void:
	audio_buffer_player.set_buffer(audio)


func _create_spawn_tween() -> Tween:
	var tween = get_tree().create_tween()
	tween.tween_property(mesh, "scale", Vector3.ONE, 1).set_ease(Tween.EASE_OUT).set_trans(
		Tween.TRANS_ELASTIC
	)

	return tween


func _create_despawn_tween() -> Tween:
	var tween = get_tree().create_tween()
	tween.tween_property(mesh, "scale", Vector3.ZERO, 1).set_ease(Tween.EASE_IN).set_trans(
		Tween.TRANS_ELASTIC
	)

	return tween


func _play_spawn_sound() -> void:
	var variation := randf_range(-spawn_sound_pitch_variation, spawn_sound_pitch_variation)
	spawn_sound.pitch_scale = 1.0 + variation
	spawn_sound.play()
