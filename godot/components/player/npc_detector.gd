extends Area3D


func _ready() -> void:
	area_entered.connect(_on_area_entered)
	area_exited.connect(_on_area_exited)


func _on_area_entered(area: Area3D):
	var npc := area as Npc
	if not npc:
		return

	GameEvents.conversation_started.emit(npc)


func _on_area_exited(area: Area3D):
	var npc := area as Npc
	if not npc:
		return

	GameEvents.conversation_ended.emit()
