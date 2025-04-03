@tool
extends Node3D

@export_tool_button("Regenerate", "Callable") var regenerate_action = regenerate

@onready var map_origin: Node3D = $MapOrigin
@onready var collision_shape: CollisionShape3D = %CollisionShape3D
@onready var ground_mesh: MeshInstance3D = %GroundMesh
@onready var wall_mesh: MeshInstance3D = %WallMesh
@onready var flower_multimesh: MultiMeshInstance3D = %MultiMeshInstance3D
# TODO: this can be just a res
@onready var flower_mesh: MeshInstance3D = %FlowerMesh

@export var ground_material: ShaderMaterial
@export var wall_material: ShaderMaterial

@export var params: MapParams:
	set(new_params):
		if not is_node_ready():
			await ready

		params = new_params
		if not params:
			return

		regenerate()

		if not params.changed.is_connected(regenerate):
			params.changed.connect(regenerate)

var map: Map


func _ready() -> void:
	if not params:
		print("ERROR: no params in map.gd")
	else:
		regenerate()


func regenerate() -> void:
	if not params:
		params = MapParams.new()
		# regenerate will be called again from params setter
		return

	map = Map.create(params)
	map_origin.position = map.get_map_origin()

	ground_mesh.mesh = map.generate_ground_mesh()
	wall_mesh.mesh = map.generate_wall_mesh()
	flower_multimesh.multimesh = map.populate_ground(flower_mesh.mesh, basis, 10000)

	ground_mesh.mesh.surface_set_material(0, ground_material)
	wall_mesh.mesh.surface_set_material(0, wall_material)

	collision_shape.shape = ground_mesh.mesh.create_trimesh_shape()
