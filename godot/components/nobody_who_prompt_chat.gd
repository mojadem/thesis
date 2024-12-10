extends NobodyWhoPromptChat

@export_file("*.md") var prompt_file

var response := ""

signal responded(response: String)


# HACK: https://github.com/nobodywho-ooo/nobodywho/issues/55
# we pad with whitespace until the prompt reaches the required size
func expand_text(text: String) -> String:
	while text.length() < 28:
		text += " "

	return text


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	completion_updated.connect(_on_completion_updated)
	completion_finished.connect(_on_completion_finished)

	if prompt_file:
		var file = FileAccess.open(prompt_file, FileAccess.READ)
		var content = file.get_as_text()
		prompt = content


func _on_completion_updated(text: String) -> void:
	response += text


func _on_completion_finished() -> void:
	responded.emit(response)
	response = ""
