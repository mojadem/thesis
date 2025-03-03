extends SttManager

@export_file var model_path: String


func _ready() -> void:
	setup(model_path)
