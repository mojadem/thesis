extends Node
class_name Spawner

@export var map: Map
@export var scene: PackedScene

var instance: Node3D

signal spawned(instance: Node3D)
signal despawned


func spawn(position: Vector3) -> void:
	instance = scene.instantiate()
	map.add_child(instance)
	instance.position = position
	spawned.emit(instance)


func despawn() -> void:
	instance.queue_free()
	despawned.emit()
