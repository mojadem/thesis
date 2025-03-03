extends TtsManager

@export_file("*.onnx.json") var model_path: String
@export var speaker_id: int = 0


func _ready() -> void:
	setup(model_path, speaker_id)
