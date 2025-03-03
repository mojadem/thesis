extends Node
class_name SttManager

@export_file var model_path: String

@onready var audio_recorder: AudioRecorder = $AudioRecorder

var stt: Stt

signal transcribed(transcription: String)


func _ready() -> void:
	stt = Stt.create(model_path)
	audio_recorder.recorded.connect(_on_recorded)


func _on_recorded(recording: PackedVector2Array, sample_rate: float) -> void:
	var samples := _convert_audio_to_mono(recording)
	var transcription := stt.transcribe(samples, sample_rate)
	transcribed.emit(transcription)


func _convert_audio_to_mono(samples: PackedVector2Array) -> PackedFloat32Array:
	return PackedFloat32Array(Array(samples).map(func(vector: Vector2): return vector.x))
