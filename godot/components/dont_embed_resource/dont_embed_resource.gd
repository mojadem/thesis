@tool
extends Node

@export var target_node: Node:
	set(value):
		target_node = value
		update()

@export var target_property: String:
	set(value):
		target_property = value
		update()

var property_path: NodePath
var res: Resource


func update() -> void:
	if not target_node or not target_property:
		return

	property_path = NodePath(target_property).get_as_property_path()


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_EDITOR_PRE_SAVE:
			res = target_node.get_indexed(property_path)
			target_node.set_indexed(property_path, null)
		NOTIFICATION_EDITOR_POST_SAVE:
			target_node.set_indexed(property_path, res)
