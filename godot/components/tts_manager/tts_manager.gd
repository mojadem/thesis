extends TtsManager

@export_file("*.onnx.json") var model_path: String


func _ready() -> void:
	setup(model_path)
