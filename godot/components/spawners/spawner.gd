extends Node
class_name Spawner

@export var map: Map
@export var scene: PackedScene


func spawn(position: Vector3) -> Node3D:
	var instance := scene.instantiate()
	map.add_child(instance)
	instance.position = position

	return instance
