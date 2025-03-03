extends Stt
class_name SttManager

@export_file var model_path: String

@onready var audio_recorder: AudioRecorder = $AudioRecorder

signal transcribed(transcription: String)


func _ready() -> void:
	setup(model_path)
	audio_recorder.recorded.connect(_on_recorded)
	connect("transcribe_finished", _on_transcribe_finished)


func _on_recorded(recording: PackedVector2Array, sample_rate: float) -> void:
	var samples := _convert_audio_to_mono(recording)
	start_transcribe(samples, sample_rate)


func _convert_audio_to_mono(samples: PackedVector2Array) -> PackedFloat32Array:
	return PackedFloat32Array(Array(samples).map(func(vector: Vector2): return vector.x))


func _on_transcribe_finished(transcription: String):
	# bubble up transcription with type safety
	transcribed.emit(transcription)
